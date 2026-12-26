import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';

Future<void> showMemoryEditorSheet(
  BuildContext context, {
  MemoryItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _MemoryEditorSheet(existing: existing),
  );
}

class _MemoryEditorSheet extends StatefulWidget {
  const _MemoryEditorSheet({this.existing});

  final MemoryItem? existing;

  @override
  State<_MemoryEditorSheet> createState() => _MemoryEditorSheetState();
}

class _MemoryEditorSheetState extends State<_MemoryEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  late MemoryCategory _category;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.existing?.content ?? '');
    _category = widget.existing?.category ?? MemoryCategory.personalPreferences;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final provider = context.read<NexusProvider>();
    if (widget.existing == null) {
      await provider.addMemory(
        title: _titleCtrl.text,
        content: _contentCtrl.text,
        category: _category,
      );
    } else {
      await provider.updateMemory(
        widget.existing!.copyWith(
          title: _titleCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
          category: _category,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEdit ? 'Edit Memory' : 'Add New Memory',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Active memories guide every Nexus AI response.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MemoryCategory>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_rounded, color: AppColors.primary),
                ),
                items: const [
                  DropdownMenuItem(
                    value: MemoryCategory.personalPreferences,
                    child: Text('Personal Preferences'),
                  ),
                  DropdownMenuItem(
                    value: MemoryCategory.projectContext,
                    child: Text('Project Context'),
                  ),
                  DropdownMenuItem(
                    value: MemoryCategory.techStack,
                    child: Text('Tech Stack'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Preferred Language & Style',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Memory Context',
                  hintText: 'Describe what Antigravity should remember...',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter memory details' : null,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppRadii.control),
                    boxShadow: AppShadows.primaryGlow,
                  ),
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: Text(
                      isEdit ? 'Update Memory' : 'Save Memory',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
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
}
