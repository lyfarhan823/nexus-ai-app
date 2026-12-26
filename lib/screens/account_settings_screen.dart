import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/antigem_models.dart';
import '../state/nexus_provider.dart';
import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/connect_engine_sheet.dart';
import 'agents_screen.dart';
import 'browser_screen.dart';
import 'checkpoints_screen.dart';
import 'jarvis_screen.dart';
import 'notes_screen.dart';
import 'private_space_screen.dart';
import 'teams_screen.dart';

/// AntiGem-inspired searchable grouped Settings & Workspace Hub screen.
class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showRemoteBridgeSheet(BuildContext context, WorkspaceHubProvider hub) {
    final cfg = hub.remoteConfig;
    final urlCtrl = TextEditingController(text: cfg.bridgeUrl);
    var mode = cfg.mode;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Connect to PC & Server Mode',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Run agents on your PC, a VPS server, or Google cloud workspace.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ('local', 'On-Device'),
                  ('pc', 'Connect to PC'),
                  ('server', 'VPS Server'),
                  ('cloud', 'Cloud Agents'),
                ].map((pair) {
                  final sel = mode == pair.$1;
                  return ChoiceChip(
                    label: Text(pair.$2),
                    selected: sel,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: sel ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => mode = pair.$1),
                  );
                }).toList(),
              ),
              if (mode != 'local') ...[
                const SizedBox(height: 14),
                TextField(
                  controller: urlCtrl,
                  decoration: InputDecoration(
                    labelText: 'Bridge / Server URL',
                    hintText: mode == 'pc'
                        ? 'http://192.168.1.10:8080'
                        : 'https://your-vps.example.com',
                    prefixIcon: const Icon(Icons.dns_rounded),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppRadii.control),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    onPressed: () async {
                      await hub.updateRemoteConfig(
                        RemoteBridgeConfig(
                          mode: mode,
                          bridgeUrl: urlCtrl.text.trim(),
                          connected: mode != 'local',
                        ),
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text(
                      'Save Connection Mode',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final hub = context.watch<WorkspaceHubProvider>();
    final user = provider.user;
    final cfg = provider.antigravityConfig;
    final query = _searchCtrl.text.trim().toLowerCase();

    bool match(String title, [String keywords = '']) {
      if (query.isEmpty) return true;
      return title.toLowerCase().contains(query) ||
          keywords.toLowerCase().contains(query);
    }

    final items = <({IconData icon, String title, String kw, VoidCallback onTap})>[
      (
        icon: Icons.electrical_services_rounded,
        title: 'Antigravity Engine',
        kw: 'google browser sign in account connect',
        onTap: () => showConnectEngineSheet(context),
      ),
      (
        icon: Icons.smart_toy_outlined,
        title: 'Agents & Saved Accounts',
        kw: 'claude codex opencode deepseek quota security',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AgentsScreen()),
        ),
      ),
      (
        icon: Icons.groups_outlined,
        title: 'AI Teams',
        kw: 'colleagues roles architect reviewer devops',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const TeamsScreen()),
        ),
      ),
      (
        icon: Icons.mic_none_rounded,
        title: 'Jarvis Voice Assistant',
        kw: 'voice hands free hindi english tts orb',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const JarvisScreen()),
        ),
      ),
      (
        icon: Icons.language_rounded,
        title: 'Built-in Browser',
        kw: 'webview preview github vercel antigravity',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const BrowserScreen()),
        ),
      ),
      (
        icon: Icons.history_rounded,
        title: 'Project Checkpoints',
        kw: 'snapshot undo restore history diff',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CheckpointsScreen()),
        ),
      ),
      (
        icon: Icons.note_alt_outlined,
        title: 'Notes & To-Dos',
        kw: 'tasks checklist pinned notes',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NotesScreen()),
        ),
      ),
      (
        icon: Icons.lock_outline_rounded,
        title: 'Private Space Vault',
        kw: 'pin passwords api keys 2fa secret vault',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PrivateSpaceScreen()),
        ),
      ),
      (
        icon: Icons.devices_rounded,
        title: 'Connect to PC & Server Mode',
        kw: 'remote vps cloud bridge pc',
        onTap: () => _showRemoteBridgeSheet(context, hub),
      ),
      (
        icon: Icons.backup_outlined,
        title: 'Export Backup JSON',
        kw: 'backup export data protection copy',
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: hub.exportBackupJson()));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Workspace backup JSON copied!')),
            );
          }
        },
      ),
    ].where((e) => match(e.title, e.kw)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Search Bar (AntiGem-style Settings Search)
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search settings, agents, vault, PC mode...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 14),

          // Profile & Mode Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.borderSoft),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.surfaceIndigoTint,
                  child: Text(
                    user?.initials ?? 'N',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? 'Nexus Builder',
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${cfg.connectionSummary} • ${hub.remoteConfig.modeLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Single grouped AntiGem-style navigation card (24px silhouette, clean separators)
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.borderSoft),
              boxShadow: AppShadows.card,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.card),
              child: Column(
                children: List.generate(items.length, (i) {
                  final row = items[i];
                  return Column(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: Icon(
                            row.icon,
                            size: 23,
                            color: AppColors.textPrimary,
                          ),
                          title: Text(
                            row.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textMuted,
                          ),
                          onTap: row.onTap,
                        ),
                      ),
                      if (i < items.length - 1)
                        const Padding(
                          padding: EdgeInsets.only(left: 56, right: 16),
                          child: Divider(height: 1),
                        ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: () => provider.signOut(),
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            label: const Text(
              'Sign Out',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.3)),
              backgroundColor: AppColors.errorTint,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Nexus AI v2.0.0 • Strictly Light Theme',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
