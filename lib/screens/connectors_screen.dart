import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../state/nexus_provider.dart';
import '../state/workspace_hub_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/connector_permission_sheet.dart';
import '../widgets/custom_connector_sheet.dart';

/// Screen 05: Upgraded Apps, Built-in MCP Servers & Skills Hub (inspired by AntiGem).
class ConnectorsScreen extends StatefulWidget {
  const ConnectorsScreen({super.key, required this.onOpenDrawer});

  final VoidCallback onOpenDrawer;

  @override
  State<ConnectorsScreen> createState() => _ConnectorsScreenState();
}

class _ConnectorsScreenState extends State<ConnectorsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  int _activeTab = 0; // 0: Dev Apps, 1: MCP Servers, 2: Skills

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddSkillDialog(BuildContext context, WorkspaceHubProvider hub) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Add Custom Skill'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Skill Name',
                hintText: 'e.g. FastAPI Backend Builder',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Instructions / Description',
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
            onPressed: () async {
              if (nameCtrl.text.trim().isNotEmpty) {
                await hub.addCustomSkill(
                  name: nameCtrl.text,
                  description: descCtrl.text,
                );
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Add Skill'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final hub = context.watch<WorkspaceHubProvider>();
    final query = _searchCtrl.text.trim().toLowerCase();

    final connectedApps = provider.connectors.where((c) => c.connected).length;
    final activeMcp = hub.mcpServers.where((m) => m.enabled).length;
    final activeSkills = hub.skills.where((s) => s.enabled).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Apps, MCP & Skills'),
        actions: [
          TextButton.icon(
            onPressed: () => _activeTab == 2
                ? _showAddSkillDialog(context, hub)
                : showCustomConnectorSheet(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(_activeTab == 2 ? 'Skill' : 'Custom'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          // Unified Summary Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(26),
              boxShadow: AppShadows.primaryGlow,
            ),
            child: Row(
              children: [
                _BannerStat('$connectedApps', 'Apps'),
                _BannerStat('$activeMcp', 'MCP'),
                _BannerStat('$activeSkills', 'Skills'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3-Tab Switcher
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _HubTab(
                    label: 'Dev Apps',
                    selected: _activeTab == 0,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                ),
                Expanded(
                  child: _HubTab(
                    label: 'MCP',
                    selected: _activeTab == 1,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                ),
                Expanded(
                  child: _HubTab(
                    label: 'Skills',
                    selected: _activeTab == 2,
                    onTap: () => setState(() => _activeTab = 2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search connectors, MCP servers, or skills...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 14),

          if (_activeTab == 0) ..._buildAppsTab(provider, query),
          if (_activeTab == 1) ..._buildMcpTab(hub, query),
          if (_activeTab == 2) ..._buildSkillsTab(hub, query),
        ],
      ),
    );
  }

  List<Widget> _buildAppsTab(NexusProvider provider, String query) {
    final filtered = provider.connectors
        .where(
          (c) =>
              query.isEmpty ||
              c.name.toLowerCase().contains(query) ||
              c.description.toLowerCase().contains(query),
        )
        .toList();

    return [
      ...filtered.map(
        (item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _OneClickConnectorCard(
            item: item,
            onTapAction: () => showConnectorPermissionSheet(context, item),
            onDelete: item.isCustom
                ? () => provider.deleteCustomConnector(item.id)
                : null,
          ),
        ),
      ),
      Container(
        decoration: BoxDecoration(
          gradient: AppColors.softCardTint,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
            width: 1.4,
          ),
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.card),
            onTap: () => showCustomConnectorSheet(context),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.add_link_rounded, color: AppColors.primary, size: 26),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Add Custom Connector (API / Webhook / MCP)',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildMcpTab(WorkspaceHubProvider hub, String query) {
    final filtered = hub.mcpServers
        .where(
          (m) =>
              query.isEmpty ||
              m.name.toLowerCase().contains(query) ||
              m.description.toLowerCase().contains(query),
        )
        .toList();

    return filtered
        .map(
          (m) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(
                color: m.enabled
                    ? AppColors.primary.withValues(alpha: 0.22)
                    : AppColors.borderSoft,
              ),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceIndigoTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.electrical_services_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${m.description} • ${m.toolCount} tools',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: m.enabled,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) => hub.toggleMcpServer(m.id),
                ),
              ],
            ),
          ),
        )
        .toList();
  }

  List<Widget> _buildSkillsTab(WorkspaceHubProvider hub, String query) {
    final filtered = hub.skills
        .where(
          (s) =>
              query.isEmpty ||
              s.name.toLowerCase().contains(query) ||
              s.description.toLowerCase().contains(query),
        )
        .toList();

    return filtered
        .map(
          (s) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(
                color: s.enabled
                    ? AppColors.secondary.withValues(alpha: 0.25)
                    : AppColors.borderSoft,
              ),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLavenderTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.auto_fix_high_rounded,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              s.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                            child: Text(
                              s.source,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: s.enabled,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) => hub.toggleSkill(s.id),
                ),
              ],
            ),
          ),
        )
        .toList();
  }
}

class _BannerStat extends StatelessWidget {
  const _BannerStat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _HubTab extends StatelessWidget {
  const _HubTab({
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

class _OneClickConnectorCard extends StatelessWidget {
  const _OneClickConnectorCard({
    required this.item,
    required this.onTapAction,
    this.onDelete,
  });

  final ConnectorItem item;
  final VoidCallback onTapAction;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color bg, Color fg) = switch (item.id) {
      'github' => (
          Icons.code_rounded,
          const Color(0xFFF1F5F9),
          const Color(0xFF0F172A),
        ),
      'vercel' => (
          Icons.change_history_rounded,
          const Color(0xFFF1F5F9),
          const Color(0xFF0F172A),
        ),
      'render' => (
          Icons.cloud_queue_rounded,
          const Color(0xFFECFDF5),
          const Color(0xFF059669),
        ),
      'heroku' => (
          Icons.dns_rounded,
          const Color(0xFFF5F3FF),
          const Color(0xFF7C3AED),
        ),
      _ => (
          Icons.extension_rounded,
          AppColors.surfaceIndigoTint,
          AppColors.primary,
        ),
    };

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: item.connected
              ? AppColors.success.withValues(alpha: 0.25)
              : AppColors.borderSoft,
        ),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.card),
          onTap: onTapAction,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: fg),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (item.connected) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: AppColors.success,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        item.connected && item.connectedAccount?.isNotEmpty == true
                            ? item.connectedAccount!
                            : item.description,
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
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: AppColors.textMuted,
                    ),
                    onPressed: onDelete,
                  ),
                if (item.connected)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successTint,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: const Text(
                      'Manage',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  )
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      child: Text(
                        'Connect',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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
}
