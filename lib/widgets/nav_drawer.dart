import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';
import 'custom_connector_sheet.dart';
import 'nexus_logo.dart';

/// Screen 03: Navigation Side Drawer matching the Nexus AI design sheet.
class NexusNavDrawer extends StatefulWidget {
  const NexusNavDrawer({
    super.key,
    required this.onNavigate,
  });

  /// 0: Chat, 1: Terminal, 2: Connectors, 3: Memories & Voice, 4: Settings
  final ValueChanged<int> onNavigate;

  @override
  State<NexusNavDrawer> createState() => _NexusNavDrawerState();
}

class _NexusNavDrawerState extends State<NexusNavDrawer> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _showRecents = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final query = _searchCtrl.text.trim().toLowerCase();
    final filteredConvs = provider.conversations
        .where(
          (c) => query.isEmpty || c.title.toLowerCase().contains(query),
        )
        .toList();

    return Drawer(
      width: MediaQuery.of(context).size.width.clamp(280.0, 326.0),
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Brand Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
              child: Row(
                children: [
                  const NexusLogo(size: 38, withContainer: false),
                  const SizedBox(width: 10),
                  const Text(
                    'Nexus AI',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Prominent Gradient "+ New Chat" Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  boxShadow: AppShadows.primaryGlow,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    onTap: () async {
                      await provider.createNewChat();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        widget.onNavigate(0);
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_rounded, color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'New Chat',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Search conversations...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 19),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 17),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.background,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.borderSoft),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.borderSoft),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Menu & Recent Conversations
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: [
                  _DrawerNavTile(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Recent Conversations',
                    trailing: Icon(
                      _showRecents
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () => setState(() => _showRecents = !_showRecents),
                  ),
                  if (_showRecents)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 6, bottom: 6),
                      child: Column(
                        children: filteredConvs.isEmpty
                            ? [
                                const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Text(
                                    'No matching conversations',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ]
                            : filteredConvs.take(5).map((conv) {
                                final active =
                                    conv.id == provider.activeConversationId &&
                                        provider.selectedNavIndex == 0;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 4),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.surfaceIndigoTint
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    clipBehavior: Clip.antiAlias,
                                    child: ListTile(
                                      dense: true,
                                      visualDensity: VisualDensity.compact,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      title: Text(
                                        conv.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: active
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: active
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                      trailing: filteredConvs.length > 1
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                size: 16,
                                                color: AppColors.textMuted,
                                              ),
                                              onPressed: () =>
                                                  provider.deleteConversation(conv.id),
                                            )
                                          : null,
                                      onTap: () async {
                                        await provider.selectConversation(conv.id);
                                        if (context.mounted) {
                                          Navigator.of(context).pop();
                                          widget.onNavigate(0);
                                        }
                                      },
                                    ),
                                  ),
                                );
                              }).toList(),
                      ),
                    ),
                  const Divider(height: 16),
                  _DrawerNavTile(
                    icon: Icons.psychology_outlined,
                    label: 'Memories & Context',
                    selected: provider.selectedNavIndex == 3,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(3);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.extension_outlined,
                    label: 'Plugins & Connectors',
                    selected: provider.selectedNavIndex == 2,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(2);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.terminal_rounded,
                    label: 'Code Terminal',
                    selected: provider.selectedNavIndex == 1,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(1);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.link_rounded,
                    label: 'Custom Connectors',
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(2);
                      Future<void>.delayed(
                        const Duration(milliseconds: 180),
                        () {
                          if (context.mounted) {
                            showCustomConnectorSheet(context);
                          }
                        },
                      );
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.graphic_eq_rounded,
                    label: 'Voice & Speech Settings',
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(3);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.settings_outlined,
                    label: 'Account & Settings',
                    selected: provider.selectedNavIndex == 4,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(4);
                    },
                  ),
                ],
              ),
            ),

            // Footer: Sync: Antigravity Hub (Connected)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.borderSoft)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.surfaceIndigoTint,
                    child: Text(
                      provider.user?.initials ?? 'N',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Sync: Antigravity Hub',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: provider.antigravityConfig.isConnected
                                    ? AppColors.success
                                    : AppColors.warning,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              provider.antigravityConfig.isConnected
                                  ? 'Connected'
                                  : 'Offline',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: provider.antigravityConfig.isConnected
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: selected ? AppColors.surfaceIndigoTint : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          leading: Icon(
            icon,
            size: 21,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
          trailing: trailing,
          onTap: onTap,
        ),
      ),
    );
  }
}
