import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/antigem_models.dart';
import '../state/nexus_provider.dart';
import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/connect_engine_sheet.dart';
import 'browser_screen.dart';

/// Multi-Agent Hub inspired by AntiGem: Antigravity, Claude Code, OpenCode, Codex, DeepSeek Harness.
class AgentsScreen extends StatelessWidget {
  const AgentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hub = context.watch<WorkspaceHubProvider>();
    final nexus = context.watch<NexusProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Agents & Accounts')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          // Live Antigravity Quota & Security Preset Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(26),
              boxShadow: AppShadows.primaryGlow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.smart_toy_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active: ${hub.activeAgent.name}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            nexus.antigravityConfig.connectionSummary,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => showConnectEngineSheet(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Sign In'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Live Plan Quota',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    value: 1.0 - hub.activeAgent.quotaUsed,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.28),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hub.activeAgent.quotaLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Security Presets (AntiGem Strict / Standard / Turbo)
          const Text(
            'Security Preset',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSoft),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                _PresetPill(
                  label: 'Strict',
                  selected: hub.securityPreset == SecurityPreset.strict,
                  onTap: () => hub.setSecurityPreset(SecurityPreset.strict),
                ),
                _PresetPill(
                  label: 'Standard',
                  selected: hub.securityPreset == SecurityPreset.standard,
                  onTap: () => hub.setSecurityPreset(SecurityPreset.standard),
                ),
                _PresetPill(
                  label: 'Turbo',
                  selected: hub.securityPreset == SecurityPreset.turbo,
                  onTap: () => hub.setSecurityPreset(SecurityPreset.turbo),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Five Coding Agents',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          ...hub.agents.map((agent) {
            final isActive = hub.activeAgentId == agent.id;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.borderSoft,
                  width: isActive ? 1.5 : 1,
                ),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.surfaceIndigoTint
                              : AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _agentIcon(agent.id),
                          color: isActive
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  agent.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: agent.connected
                                        ? AppColors.success
                                        : AppColors.textMuted,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${agent.provider} • ${agent.defaultModel}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: agent.enabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.primary,
                        onChanged: (_) => hub.toggleAgentEnabled(agent.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    agent.tagline,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            if (agent.id == 'antigravity') {
                              await showConnectEngineSheet(context);
                            } else {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BrowserScreen(
                                    initialUrl: agent.loginUrl,
                                    pageTitle: 'Sign in: ${agent.name}',
                                    onLinkAccount: (url) async {
                                      await hub.connectAgent(
                                        agent.id,
                                        accountLabel: 'Browser linked',
                                      );
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.open_in_browser_rounded,
                            size: 16,
                          ),
                          label: Text(
                            agent.connected ? 'Connected' : 'Browser Sign In',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: isActive
                                ? AppColors.primaryGradient
                                : const LinearGradient(
                                    colors: [
                                      AppColors.surfaceSubtle,
                                      AppColors.surfaceSubtle,
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              hub.setActiveAgent(agent.id);
                              await nexus.switchModel(agent.defaultModel);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Switched active agent to ${agent.name}',
                                    ),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            child: Text(
                              isActive ? 'Active' : 'Use Agent',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isActive
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 12),

          // Saved Antigravity Accounts Switcher (like AgyAccountsUi.kt)
          Row(
            children: [
              const Text(
                'Saved Google Accounts',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showAddAccountDialog(context, hub),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Add'),
              ),
            ],
          ),
          ...hub.accounts.map(
            (acc) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: acc.isActive
                      ? AppColors.success.withValues(alpha: 0.35)
                      : AppColors.borderSoft,
                ),
                boxShadow: AppShadows.card,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.surfaceIndigoTint,
                    child: Text(
                      acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'G',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    acc.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${acc.email} • ${acc.planLabel}'),
                  trailing: acc.isActive
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                        )
                      : IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => hub.deleteAccount(acc.id),
                        ),
                  onTap: () => hub.switchAccount(acc.id),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _agentIcon(String id) => switch (id) {
    'antigravity' => Icons.auto_awesome_rounded,
    'claude' => Icons.psychology_alt_rounded,
    'opencode' => Icons.code_rounded,
    'codex' => Icons.terminal_rounded,
    _ => Icons.bolt_rounded,
  };

  void _showAddAccountDialog(BuildContext context, WorkspaceHubProvider hub) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Add Google Login'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Account Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email Address'),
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
              if (emailCtrl.text.trim().isNotEmpty) {
                hub.addSavedAccount(
                  name: nameCtrl.text.isEmpty ? 'Google User' : nameCtrl.text,
                  email: emailCtrl.text,
                );
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _PresetPill extends StatelessWidget {
  const _PresetPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
