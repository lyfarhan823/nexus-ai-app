import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';

/// Screen 04: Integrated Code Terminal & File Viewer matching the design sheet.
class TerminalScreen extends StatefulWidget {
  const TerminalScreen({
    super.key,
    required this.onOpenDrawer,
  });

  final VoidCallback onOpenDrawer;

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TextEditingController _cmdCtrl = TextEditingController();
  final ScrollController _logScrollCtrl = ScrollController();
  int _activeTab = 0; // 0: Terminal (>_), 1: File Explorer

  static const List<String> _shortcuts = [
    'Tab',
    'Ctrl+C',
    'git push',
    'ls',
    'cd',
    '↑',
    '↓',
  ];

  @override
  void dispose() {
    _cmdCtrl.dispose();
    _logScrollCtrl.dispose();
    super.dispose();
  }

  void _runCommand(String cmd) {
    final provider = context.read<NexusProvider>();
    provider.runTerminalCommand(cmd);
    _cmdCtrl.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScrollCtrl.hasClients) {
        _logScrollCtrl.animateTo(
          _logScrollCtrl.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleShortcut(String label) {
    final provider = context.read<NexusProvider>();
    switch (label) {
      case 'Tab':
        final txt = _cmdCtrl.text;
        _cmdCtrl.text = txt.isEmpty ? 'flutter ' : '$txt  ';
        _cmdCtrl.selection =
            TextSelection.collapsed(offset: _cmdCtrl.text.length);
      case 'Ctrl+C':
        _cmdCtrl.clear();
        provider.runTerminalCommand('echo ^C');
      case '↑':
        final prev = provider.previousCommand();
        if (prev != null) {
          _cmdCtrl.text = prev;
          _cmdCtrl.selection =
              TextSelection.collapsed(offset: _cmdCtrl.text.length);
        }
      case '↓':
        final next = provider.nextCommand();
        if (next != null) {
          _cmdCtrl.text = next;
          _cmdCtrl.selection =
              TextSelection.collapsed(offset: _cmdCtrl.text.length);
        }
      case 'cd':
        _cmdCtrl.text = 'cd lib';
        _cmdCtrl.selection =
            TextSelection.collapsed(offset: _cmdCtrl.text.length);
      default:
        _runCommand(label);
    }
  }

  void _showNewFileDialog() {
    final nameCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Create Workspace File'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Filename',
                hintText: 'agent_helper.dart',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Initial Code (optional)',
                hintText: '// Write Dart/Python/JS code...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context
                  .read<NexusProvider>()
                  .addWorkspaceFile(nameCtrl.text, contentCtrl.text);
              Navigator.of(ctx).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Code Terminal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear terminal',
            onPressed: () => provider.runTerminalCommand('clear'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Segmented Tab Bar: Terminal (>_) | File Explorer
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentedTab(
                      label: 'Terminal (>_)',
                      selected: _activeTab == 0,
                      onTap: () => setState(() => _activeTab = 0),
                    ),
                  ),
                  Expanded(
                    child: _SegmentedTab(
                      label: 'File Explorer',
                      selected: _activeTab == 1,
                      onTap: () => setState(() => _activeTab = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _activeTab == 0
                ? _buildTerminalTab(provider)
                : _buildFileExplorerTab(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalTab(NexusProvider provider) {
    return Column(
      children: [
        // Light-themed monospace console card with crisp window header
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.borderSoft),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadii.card),
                    ),
                    border: Border(
                      bottom: BorderSide(color: AppColors.borderSoft),
                    ),
                  ),
                  child: Row(
                    children: [
                      const _WindowDot(Color(0xFFFCA5A5)),
                      const SizedBox(width: 6),
                      const _WindowDot(Color(0xFFFCD34D)),
                      const SizedBox(width: 6),
                      const _WindowDot(Color(0xFF6EE7B7)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          provider.currentWorkingDir,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.mono(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceIndigoTint,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: const Text(
                          'main',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _logScrollCtrl,
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.terminalLogs.length,
                    itemBuilder: (context, index) {
                      final entry = provider.terminalLogs[index];
                      final color = switch (entry.type) {
                        TerminalLineType.command => AppColors.primary,
                        TerminalLineType.success => AppColors.success,
                        TerminalLineType.warning => AppColors.warning,
                        TerminalLineType.error => AppColors.error,
                        TerminalLineType.info => AppColors.textSecondary,
                        TerminalLineType.output => AppColors.textPrimary,
                      };
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SelectableText(
                          entry.text,
                          style: AppTheme.mono(
                            fontSize: 12.5,
                            color: color,
                            fontWeight: entry.type == TerminalLineType.command
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Quick-Action Shortcut Bar above keyboard
        SizedBox(
          height: 38,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _shortcuts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final label = _shortcuts[index];
              return ActionChip(
                label: Text(
                  label,
                  style: AppTheme.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onPressed: () => _handleShortcut(label),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // Command Input Row
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.control),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  Text(
                    '\$',
                    style: AppTheme.mono(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _cmdCtrl,
                      style: AppTheme.mono(fontSize: 13.5),
                      textInputAction: TextInputAction.send,
                      onSubmitted: _runCommand,
                      decoration: const InputDecoration(
                        hintText: 'Enter command (e.g. git status, ls, help)',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.send_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    onPressed: () => _runCommand(_cmdCtrl.text),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileExplorerTab(NexusProvider provider) {
    final selected = provider.selectedFile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.borderSoft),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Files',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                    tooltip: 'Add file',
                    onPressed: _showNewFileDialog,
                  ),
                ],
              ),
              const Divider(),
              ...provider.workspaceFiles.map((file) {
                final isSel = !file.isDirectory && selected?.path == file.path;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => provider.selectWorkspaceFile(file),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      10.0 + file.depth * 18.0,
                      9,
                      10,
                      9,
                    ),
                    decoration: BoxDecoration(
                      color: isSel
                          ? AppColors.surfaceIndigoTint
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          file.isDirectory
                              ? Icons.folder_rounded
                              : Icons.insert_drive_file_outlined,
                          size: 18,
                          color: file.isDirectory
                              ? AppColors.secondary
                              : isSel
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          file.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                isSel || file.isDirectory ? FontWeight.w700 : FontWeight.w500,
                            color: isSel
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        if (selected != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.borderSoft),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.code_rounded, size: 17, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selected.path,
                        style: AppTheme.mono(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                SelectableText(
                  selected.content,
                  style: AppTheme.mono(fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SegmentedTab extends StatelessWidget {
  const _SegmentedTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected ? AppShadows.card : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _WindowDot extends StatelessWidget {
  const _WindowDot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
