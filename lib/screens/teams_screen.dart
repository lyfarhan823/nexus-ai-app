import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/nexus_provider.dart';
import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';

/// AI Teams screen inspired by AntiGem: AI colleagues with roles, memory & assigned agents.
class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  static const List<int> _palette = [
    0xFF6366F1,
    0xFF8B5CF6,
    0xFF0EA5E9,
    0xFF10B981,
    0xFFF59E0B,
    0xFFEC4899,
  ];

  void _showAddMemberSheet(BuildContext context, WorkspaceHubProvider hub) {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final memCtrl = TextEditingController();
    var selectedAgent = hub.activeAgentId;
    var colorVal = _palette.first;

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add AI Team Member',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'e.g. Rohan',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Role',
                    hintText: 'e.g. UI Designer / Security Auditor',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedAgent,
                  decoration: const InputDecoration(labelText: 'Assigned Agent'),
                  items: hub.agents
                      .map(
                        (a) => DropdownMenuItem(
                          value: a.id,
                          child: Text(a.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedAgent = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: memCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Member Memory',
                    hintText: 'Focus, tone or rules for this colleague...',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: _palette
                      .map(
                        (c) => GestureDetector(
                          onTap: () => setState(() => colorVal = c),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color(c),
                              shape: BoxShape.circle,
                              border: colorVal == c
                                  ? Border.all(
                                      color: AppColors.textPrimary,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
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
                        if (nameCtrl.text.trim().isEmpty) return;
                        await hub.addTeamMember(
                          name: nameCtrl.text,
                          role: roleCtrl.text.isEmpty ? 'Specialist' : roleCtrl.text,
                          agentId: selectedAgent,
                          memory: memCtrl.text,
                          colorValue: colorVal,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      child: const Text(
                        'Add Member',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hub = context.watch<WorkspaceHubProvider>();
    final nexus = context.read<NexusProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI Teams'),
        actions: [
          TextButton.icon(
            onPressed: () => _showAddMemberSheet(context, hub),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
            label: const Text('New'),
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
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppShadows.primaryGlow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.groups_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${hub.teamMembers.length} AI colleagues with their own roles, memories & agents.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...hub.teamMembers.map((member) {
            final color = Color(member.colorValue);
            final agent = hub.agents.firstWhere(
              (a) => a.id == member.agentId,
              orElse: () => hub.agents.first,
            );
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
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
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: color.withValues(alpha: 0.14),
                        child: Text(
                          member.name.isNotEmpty
                              ? member.name[0].toUpperCase()
                              : 'A',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${member.role} • ${agent.name}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () => hub.deleteTeamMember(member.id),
                      ),
                    ],
                  ),
                  if (member.memory.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      member.memory,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (member.routines.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: member.routines
                          .map(
                            (r) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(AppRadii.pill),
                                border: Border.all(color: AppColors.borderSoft),
                              ),
                              child: Text(
                                r,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        hub.setActiveAgent(agent.id);
                        await nexus.switchModel(
                          '${member.name} (${agent.name})',
                        );
                        nexus.setNavIndex(0);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                      label: Text('Chat with ${member.name}'),
                    ),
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
