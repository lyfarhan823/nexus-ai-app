import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/connect_engine_sheet.dart';
import '../widgets/formatted_text.dart';
import '../widgets/nexus_logo.dart';
import '../widgets/tts_player_bar.dart';
import '../widgets/voice_waveform.dart';
import 'agents_screen.dart';
import 'browser_screen.dart';
import 'checkpoints_screen.dart';
import 'jarvis_screen.dart';
import 'notes_screen.dart';
import 'private_space_screen.dart';
import 'teams_screen.dart';

/// Screen 02: Upgraded Main AI Chat & Agent Workspace.
class ChatWorkspaceScreen extends StatefulWidget {
  const ChatWorkspaceScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onOpenTerminal,
    required this.onOpenConnectors,
  });

  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenTerminal;
  final VoidCallback onOpenConnectors;

  @override
  State<ChatWorkspaceScreen> createState() => _ChatWorkspaceScreenState();
}

class _ChatWorkspaceScreenState extends State<ChatWorkspaceScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _showAttachMenu = false;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? overrideText]) async {
    final provider = context.read<NexusProvider>();
    final hub = context.read<WorkspaceHubProvider>();
    final raw = (overrideText ?? _inputCtrl.text).trim();
    if (raw.isEmpty && provider.pendingAttachments.isEmpty) return;

    // Intercept AntiGem slash commands
    if (raw.startsWith('/')) {
      if (overrideText == null) _inputCtrl.clear();
      setState(() => _showAttachMenu = false);
      final cmd = raw.split(' ').first.toLowerCase();
      switch (cmd) {
        case '/browser':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const BrowserScreen()),
          );
          return;
        case '/jarvis':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const JarvisScreen()),
          );
          return;
        case '/team':
        case '/teams':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TeamsScreen()),
          );
          return;
        case '/notes':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NotesScreen()),
          );
          return;
        case '/vault':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PrivateSpaceScreen()),
          );
          return;
        case '/checkpoint':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CheckpointsScreen()),
          );
          return;
        case '/agents':
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AgentsScreen()),
          );
          return;
        case '/terminal':
          widget.onOpenTerminal();
          return;
        case '/plan':
          hub.togglePlanMode();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(hub.planMode ? 'Plan Mode enabled' : 'Plan Mode off'),
            ),
          );
          return;
      }
    }

    if (overrideText == null) _inputCtrl.clear();
    setState(() => _showAttachMenu = false);

    // Automatically save a hidden Project Checkpoint before every agent message
    await hub.createCheckpoint(
      label: raw.length > 36 ? '${raw.substring(0, 36)}...' : raw,
      isAuto: true,
    );

    final effective = hub.planMode ? '[PLAN MODE] $raw' : raw;
    await provider.sendMessage(effective);
    _scrollToBottom();
  }

  Future<void> _toggleMic() async {
    final provider = context.read<NexusProvider>();
    if (provider.stt.isListening) {
      await provider.stt.stopListening();
      if (_inputCtrl.text.trim().isNotEmpty) {
        await _send();
      }
      return;
    }

    final started = await provider.stt.startListening(
      localeId: provider.voiceSettings.localeId,
      onResult: (words) {
        _inputCtrl.text = words;
        _inputCtrl.selection = TextSelection.fromPosition(
          TextPosition(offset: _inputCtrl.text.length),
        );
        setState(() {});
      },
    );

    if (!started && mounted && provider.stt.lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.stt.lastError!)),
      );
      provider.stt.clearError();
    }
  }

  Future<void> _pickAttachment(String type) async {
    final provider = context.read<NexusProvider>();
    setState(() => _showAttachMenu = false);
    MessageAttachment? item;
    switch (type) {
      case 'camera':
        item = await provider.attachments.pickPhoto(fromCamera: true);
      case 'photo':
        item = await provider.attachments.pickPhoto(fromCamera: false);
      case 'document':
        item = await provider.attachments.pickDocument();
      case 'code':
        item = await provider.attachments.pickCodeFile();
    }
    if (item != null) {
      provider.addPendingAttachment(item);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No file selected'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _openModelPicker(BuildContext context, NexusProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Switch Agent / Model',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...provider.availableModels.map((model) {
                final active = model == provider.antigravityConfig.activeModel;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.surfaceIndigoTint
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.borderSoft,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: Icon(
                        Icons.auto_awesome_rounded,
                        color: active
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      title: Text(
                        model,
                        style: TextStyle(
                          fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      trailing: active
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.success,
                            )
                          : null,
                      onTap: () async {
                        await provider.switchModel(model);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final conversation = provider.activeConversation;
    final cfg = provider.antigravityConfig;
    final hasText =
        _inputCtrl.text.trim().isNotEmpty || provider.pendingAttachments.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.borderSoft),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
          onPressed: widget.onOpenDrawer,
          tooltip: 'Open Menu',
        ),
        titleSpacing: 0,
        centerTitle: true,
        title: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          onTap: () => _openModelPicker(context, provider),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: cfg.isConnected ? AppColors.success : AppColors.warning,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    cfg.activeModel,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.surfaceIndigoTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '>_',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  height: 1,
                ),
              ),
            ),
            onPressed: widget.onOpenTerminal,
            tooltip: 'Open Code Terminal',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Subtle banner prompting 1-click Antigravity connect if not connected yet
              if (!cfg.isConnected)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.softCardTint,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                      boxShadow: AppShadows.card,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceIndigoTint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.open_in_browser_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Connect Google Antigravity in 1 click',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => showConnectEngineSheet(context),
                          child: const Text(
                            'Connect',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Chat Message Feed
              Expanded(
                child: ListView(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  children: [
                    // Quick Starter Action Chips for instant clarity
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _QuickPromptChip(
                            icon: Icons.mic_rounded,
                            label: 'Jarvis',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const JarvisScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.language_rounded,
                            label: 'Browser',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const BrowserScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.groups_rounded,
                            label: 'Teams',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const TeamsScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.smart_toy_rounded,
                            label: '5 Agents',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AgentsScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.rule_folder_rounded,
                            label: 'Plan Mode',
                            onTap: () => _send('/plan'),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.note_alt_rounded,
                            label: 'Notes',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const NotesScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.history_rounded,
                            label: 'Checkpoints',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CheckpointsScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.lock_rounded,
                            label: 'Vault',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PrivateSpaceScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickPromptChip(
                            icon: Icons.volume_up_rounded,
                            label: 'Hindi TTS',
                            onTap: () => _send('Mujhe Hindi me apna intro batao'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    ...conversation.messages.map(
                      (msg) => _MessageItem(
                        message: msg,
                        onViewTerminal: widget.onOpenTerminal,
                      ),
                    ),
                  ],
                ),
              ),

              // Live Voice Command Banner
              ListenableBuilder(
                listenable: provider.stt,
                builder: (context, _) {
                  if (!provider.stt.isListening) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                      ),
                      boxShadow: AppShadows.floating,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.mic_rounded,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Listening (${provider.voiceSettings.localeId})...',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              VoiceWaveform(
                                active: true,
                                barCount: 22,
                                height: 18,
                                intensity: 0.6 + provider.stt.soundLevel * 0.4,
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _toggleMic,
                          child: const Text('Done'),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Pending Attachments Strip
              if (provider.pendingAttachments.isNotEmpty)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: provider.pendingAttachments.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final att = provider.pendingAttachments[index];
                      return Chip(
                        backgroundColor: AppColors.surfaceIndigoTint,
                        side: BorderSide(
                          color: AppColors.primary.withValues(alpha: 0.2),
                        ),
                        avatar: Icon(
                          switch (att.kind) {
                            AttachmentKind.photo => Icons.image_outlined,
                            AttachmentKind.document =>
                              Icons.description_outlined,
                            AttachmentKind.code => Icons.code_rounded,
                          },
                          size: 16,
                          color: AppColors.primary,
                        ),
                        label: Text(
                          att.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        onDeleted: () =>
                            provider.removePendingAttachment(att.id),
                      );
                    },
                  ),
                ),

              // Floating Input Bar (positioned above Bottom Nav Bar)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                    boxShadow: AppShadows.floating,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => setState(
                          () => _showAttachMenu = !_showAttachMenu,
                        ),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _showAttachMenu
                                ? AppColors.surfaceIndigoTint
                                : AppColors.surfaceSubtle,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _showAttachMenu
                                ? Icons.close_rounded
                                : Icons.add_rounded,
                            color: _showAttachMenu
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          minLines: 1,
                          maxLines: 4,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _send(),
                          textInputAction: TextInputAction.send,
                          decoration: const InputDecoration(
                            hintText: 'Ask Antigravity or run a command...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: provider.stt,
                        builder: (context, _) {
                          final listening = provider.stt.isListening;
                          return InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: _toggleMic,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: listening
                                    ? const LinearGradient(
                                        colors: [
                                          Color(0xFFEF4444),
                                          Color(0xFFF97316),
                                        ],
                                      )
                                    : AppColors.primaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: AppShadows.primaryGlow,
                              ),
                              child: Icon(
                                listening
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          );
                        },
                      ),
                      if (hasText) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: provider.isSending ? null : () => _send(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: AppColors.textPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: provider.isSending
                                ? const Padding(
                                    padding: EdgeInsets.all(11),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.arrow_upward_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Anchored Attachment Popover Menu
          if (_showAttachMenu)
            Positioned(
              left: 16,
              bottom: 74,
              child: Container(
                width: 215,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.borderSoft),
                  boxShadow: AppShadows.floating,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _AttachMenuItem(
                      icon: Icons.photo_outlined,
                      label: 'Photo',
                      onTap: () => _pickAttachment('photo'),
                    ),
                    _AttachMenuItem(
                      icon: Icons.camera_alt_outlined,
                      label: 'Camera',
                      onTap: () => _pickAttachment('camera'),
                    ),
                    _AttachMenuItem(
                      icon: Icons.description_outlined,
                      label: 'Document / PDF',
                      onTap: () => _pickAttachment('document'),
                    ),
                    _AttachMenuItem(
                      icon: Icons.code_rounded,
                      label: 'Code File',
                      onTap: () => _pickAttachment('code'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickPromptChip extends StatelessWidget {
  const _QuickPromptChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachMenuItem extends StatelessWidget {
  const _AttachMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            Icon(icon, size: 19, color: AppColors.primary),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageItem extends StatelessWidget {
  const _MessageItem({
    required this.message,
    required this.onViewTerminal,
  });

  final ChatMessage message;
  final VoidCallback onViewTerminal;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final time = DateFormat('h:mm a').format(message.timestamp);

    if (isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16, left: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.userBubbleGradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(6),
                ),
                boxShadow: AppShadows.primaryGlow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.attachments.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: message.attachments
                          .map(
                            (a) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    switch (a.kind) {
                                      AttachmentKind.photo =>
                                        Icons.image_outlined,
                                      AttachmentKind.document =>
                                        Icons.description_outlined,
                                      AttachmentKind.code => Icons.code_rounded,
                                    },
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    a.name,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    message.content,
                    style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.45,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: NexusLogo(size: 32, withContainer: true),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.agentTask != null) ...[
                  _AgentExecutionCard(
                    task: message.agentTask!,
                    onViewTerminal: onViewTerminal,
                  ),
                  const SizedBox(height: 8),
                ],
                if (message.content.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(6),
                        topRight: Radius.circular(24),
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      ),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.1),
                      ),
                      boxShadow: AppShadows.card,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FormattedMessageText(text: message.content),
                        TtsPlayerBar(
                          messageId: message.id,
                          text: message.content,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  '${message.modelLabel ?? 'Antigravity Agent v2.0'} • $time',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AgentExecutionCard extends StatelessWidget {
  const _AgentExecutionCard({
    required this.task,
    required this.onViewTerminal,
  });

  final AgentTaskInfo task;
  final VoidCallback onViewTerminal;

  @override
  Widget build(BuildContext context) {
    final color = task.status == 'failed'
        ? AppColors.error
        : task.isRunning
            ? AppColors.primary
            : AppColors.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF5F3FF), Color(0xFFEEF2FF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          if (task.isRunning)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          else
            Icon(
              task.status == 'failed'
                  ? Icons.error_outline_rounded
                  : Icons.auto_awesome_rounded,
              size: 16,
              color: color,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                InkWell(
                  onTap: onViewTerminal,
                  child: const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Text(
                      '[View Terminal]',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
