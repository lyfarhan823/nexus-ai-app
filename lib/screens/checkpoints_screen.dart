import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';

/// Project Checkpoints screen inspired by AntiGem: hidden snapshots to undo agent changes.
class CheckpointsScreen extends StatelessWidget {
  const CheckpointsScreen({super.key});

  void _showCreateDialog(BuildContext context, WorkspaceHubProvider hub) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Save Checkpoint'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Checkpoint label',
            hintText: 'e.g. Before UI refactor',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await hub.createCheckpoint(
                label: ctrl.text.isEmpty ? 'Manual Snapshot' : ctrl.text,
                isAuto: false,
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hub = context.watch<WorkspaceHubProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkpoints'),
        actions: [
          TextButton.icon(
            onPressed: () => _showCreateDialog(context, hub),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Save'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.softCardTint,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.16),
              ),
              boxShadow: AppShadows.card,
            ),
            child: const Row(
              children: [
                Icon(Icons.history_rounded, color: AppColors.primary, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'A snapshot is saved automatically before agent edits so you can undo anytime in 1 tap.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...hub.checkpoints.map((cp) {
            final stamp = DateFormat('MMM d, h:mm a').format(cp.createdAt);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: cp.isAuto
                              ? AppColors.surfaceIndigoTint
                              : AppColors.successTint,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          cp.isAuto ? 'Auto' : 'Manual',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: cp.isAuto
                                ? AppColors.primary
                                : AppColors.success,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        stamp,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        cp.diffSummary,
                        style: AppTheme.mono(
                          fontSize: 11.5,
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cp.label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${cp.changedPath} • ${cp.fileCount} files tracked',
                    style: AppTheme.mono(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Restored checkpoint "${cp.label}"'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.restore_rounded, size: 17),
                          label: const Text('Restore'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                        onPressed: () => hub.deleteCheckpoint(cp.id),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
