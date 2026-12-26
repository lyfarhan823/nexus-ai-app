import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';

/// Notes & To-Dos screen inspired by AntiGem (also accessible to agents via MCP).
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _todoCtrl = TextEditingController();
  int _tab = 0; // 0: Notes, 1: To-Dos

  @override
  void dispose() {
    _todoCtrl.dispose();
    super.dispose();
  }

  void _showNewNoteDialog(BuildContext context, WorkspaceHubProvider hub) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('New Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bodyCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Note content'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await hub.addNote(title: titleCtrl.text, body: bodyCtrl.text);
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
    final doneCount = hub.todos.where((t) => t.done).length;
    final progress = hub.todos.isEmpty ? 0.0 : doneCount / hub.todos.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notes & To-Dos'),
        actions: [
          if (_tab == 0)
            TextButton.icon(
              onPressed: () => _showNewNoteDialog(context, hub),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Note'),
            ),
          const SizedBox(width: 6),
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
                    child: _TabPill(
                      label: 'Notes (${hub.notes.length})',
                      selected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                  ),
                  Expanded(
                    child: _TabPill(
                      label: 'To-Dos ($doneCount/${hub.todos.length})',
                      selected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _tab == 0
                ? ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: hub.notes.length,
                    itemBuilder: (context, i) {
                      final note = hub.notes[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadii.card),
                          border: Border.all(
                            color: note.pinned
                                ? AppColors.primary.withValues(alpha: 0.28)
                                : AppColors.borderSoft,
                          ),
                          boxShadow: AppShadows.card,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    note.title,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    note.pinned
                                        ? Icons.push_pin_rounded
                                        : Icons.push_pin_outlined,
                                    size: 18,
                                    color: note.pinned
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                  ),
                                  onPressed: () => hub.togglePinNote(note.id),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.error,
                                  ),
                                  onPressed: () => hub.deleteNote(note.id),
                                ),
                              ],
                            ),
                            Text(
                              note.body,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              DateFormat('MMM d, h:mm a').format(note.updatedAt),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    children: [
                      // Add todo input
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _todoCtrl,
                              onSubmitted: (v) {
                                hub.addTodo(v);
                                _todoCtrl.clear();
                              },
                              decoration: const InputDecoration(
                                hintText: 'Add a task...',
                                prefixIcon: Icon(Icons.check_box_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.all(14),
                            ),
                            onPressed: () {
                              hub.addTodo(_todoCtrl.text);
                              _todoCtrl.clear();
                            },
                            icon: const Icon(Icons.add_rounded, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          color: AppColors.success,
                          backgroundColor: AppColors.surfaceSubtle,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...hub.todos.map(
                        (todo) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.borderSoft),
                            boxShadow: AppShadows.card,
                          ),
                          child: CheckboxListTile(
                            value: todo.done,
                            activeColor: AppColors.success,
                            title: Text(
                              todo.text,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                decoration: todo.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.done
                                    ? AppColors.textMuted
                                    : AppColors.textPrimary,
                              ),
                            ),
                            secondary: IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              onPressed: () => hub.deleteTodo(todo.id),
                            ),
                            onChanged: (_) => hub.toggleTodo(todo.id),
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

class _TabPill extends StatelessWidget {
  const _TabPill({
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
