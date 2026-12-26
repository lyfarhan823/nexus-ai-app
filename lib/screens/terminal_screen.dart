import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';
import 'browser_screen.dart';
import 'checkpoints_screen.dart';

/// Screen 04: Upgraded IDE with 3 tabs — Terminal (>_), editable Code Editor, and Git Diff/Commit.
class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TextEditingController _cmdCtrl = TextEditingController();
  final TextEditingController _editorCtrl = TextEditingController();
  final TextEditingController _commitCtrl = TextEditingController();
  final ScrollController _logScrollCtrl = ScrollController();

  int _activeTab = 0; // 0: Terminal, 1: Editor, 2: Git
  String? _loadedFilePath;
  String? _expandedDiffPath;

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
    _editorCtrl.dispose();
    _commitCtrl.dispose();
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
        _cmdCtrl.text = _cmdCtrl.text.isEmpty ? 'flutter ' : '${_cmdCtrl.text}  ';
        _cmdCtrl.selection = TextSelection.collapsed(offset: _cmdCtrl.text.length);
      case 'Ctrl+C':
        _cmdCtrl.clear();
        provider.runTerminalCommand('echo ^C');
      case '↑':
        final prev = provider.previousCommand();
        if (prev != null) {
          _cmdCtrl.text = prev;
          _cmdCtrl.selection = TextSelection.collapsed(offset: prev.length);
        }
      case '↓':
        final next = provider.nextCommand();
        if (next != null) {
          _cmdCtrl.text = next;
          _cmdCtrl.selection = TextSelection.collapsed(offset: next.length);
        }
      case 'cd':
        _cmdCtrl.text = 'cd lib';
        _cmdCtrl.selection = TextSelection.collapsed(offset: _cmdCtrl.text.length);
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
            const SizedBox(height: 10),
            TextField(
              controller: contentCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Initial Code'),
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
    final hub = context.watch<WorkspaceHubProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('IDE & Terminal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Checkpoints',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CheckpointsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.language_rounded),
            tooltip: 'Preview in Browser',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const BrowserScreen(
                  initialUrl: 'https://github.com/lyfarhan823/nexus-ai-app',
                  pageTitle: 'Live Preview & Repo',
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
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
                      label: 'Terminal',
                      selected: _activeTab == 0,
                      onTap: () => setState(() => _activeTab = 0),
                    ),
                  ),
                  Expanded(
                    child: _SegmentedTab(
                      label: 'Editor',
                      selected: _activeTab == 1,
                      onTap: () => setState(() => _activeTab = 1),
                    ),
                  ),
                  Expanded(
                    child: _SegmentedTab(
                      label: 'Git (${hub.gitChanges.length})',
                      selected: _activeTab == 2,
                      onTap: () => setState(() => _activeTab = 2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: switch (_activeTab) {
              0 => _buildTerminalTab(provider),
              1 => _buildEditorTab(provider, hub),
              _ => _buildGitTab(provider, hub),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalTab(NexusProvider provider) {
    return Column(
      children: [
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadii.card),
                    ),
                    border: Border(bottom: BorderSide(color: AppColors.borderSoft)),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
                      hintText: 'Enter command (git status, ls, help)',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                  onPressed: () => _runCommand(_cmdCtrl.text),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditorTab(NexusProvider provider, WorkspaceHubProvider hub) {
    final selected = provider.selectedFile;
    if (selected != null && _loadedFilePath != selected.path) {
      _loadedFilePath = selected.path;
      _editorCtrl.text = selected.content;
    }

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
                    'Workspace Files',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppColors.primary,
                    ),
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
                    padding: EdgeInsets.fromLTRB(10.0 + file.depth * 18.0, 9, 10, 9),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.surfaceIndigoTint : Colors.transparent,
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
                            fontWeight: isSel || file.isDirectory
                                ? FontWeight.w700
                                : FontWeight.w500,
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
                    const Icon(Icons.edit_note_rounded, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        selected.path,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.mono(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await hub.createCheckpoint(
                          label: 'Saved ${selected.name}',
                          changedPath: selected.path,
                          isAuto: true,
                        );
                        provider.updateWorkspaceFileContent(
                          selected.path,
                          _editorCtrl.text,
                        );
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Saved ${selected.name}')),
                          );
                        }
                      },
                      icon: const Icon(Icons.save_rounded, size: 17),
                      label: const Text('Save'),
                    ),
                  ],
                ),
                const Divider(height: 16),
                TextField(
                  controller: _editorCtrl,
                  maxLines: 10,
                  style: AppTheme.mono(fontSize: 12.5, height: 1.55),
                  decoration: const InputDecoration(
                    fillColor: AppColors.background,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGitTab(NexusProvider provider, WorkspaceHubProvider hub) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        // Commit Composer Card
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
              const Row(
                children: [
                  Icon(Icons.alt_route_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Branch: main',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _commitCtrl,
                decoration: const InputDecoration(
                  hintText: 'Commit message (e.g. feat: add teams view)',
                  prefixIcon: Icon(Icons.commit_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        onPressed: () {
                          final msg = hub.commitGitChanges(_commitCtrl.text);
                          _commitCtrl.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        },
                        icon: const Icon(Icons.check_rounded, color: Colors.white),
                        label: const Text(
                          'Commit',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      provider.runTerminalCommand('git push');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Triggered git push')),
                      );
                    },
                    icon: const Icon(Icons.cloud_upload_outlined, size: 17),
                    label: const Text('Push'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'Changed Files & Diffs',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (hub.gitChanges.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.successTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Working tree clean — all changes committed!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          ...hub.gitChanges.map((change) {
            final expanded = _expandedDiffPath == change.path;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderSoft),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      dense: true,
                      leading: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: change.status == 'A'
                              ? AppColors.successTint
                              : AppColors.warningTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          change.status,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: change.status == 'A'
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ),
                      ),
                      title: Text(
                        change.path,
                        style: AppTheme.mono(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Icon(
                        expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                      ),
                      onTap: () => setState(
                        () => _expandedDiffPath = expanded ? null : change.path,
                      ),
                    ),
                  ),
                  if (expanded)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: change.diff.split('\n').map((line) {
                          final isAdd = line.startsWith('+');
                          final isDel = line.startsWith('-');
                          return Container(
                            width: double.infinity,
                            color: isAdd
                                ? AppColors.successTint
                                : isDel
                                    ? AppColors.errorTint
                                    : Colors.transparent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1.5,
                            ),
                            child: Text(
                              line,
                              style: AppTheme.mono(
                                fontSize: 11.5,
                                color: isAdd
                                    ? AppColors.success
                                    : isDel
                                        ? AppColors.error
                                        : AppColors.textSecondary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            );
          }),

        const SizedBox(height: 14),
        const Text(
          'Recent Commits',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: hub.gitCommits
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(c, style: AppTheme.mono(fontSize: 11.8)),
                  ),
                )
                .toList(),
          ),
        ),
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
            fontSize: 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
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
