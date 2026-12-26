import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/agents_screen.dart';
import '../screens/browser_screen.dart';
import '../screens/checkpoints_screen.dart';
import '../screens/jarvis_screen.dart';
import '../screens/notes_screen.dart';
import '../screens/private_space_screen.dart';
import '../screens/teams_screen.dart';
import '../state/nexus_provider.dart';
import '../theme/app_theme.dart';
import 'nexus_logo.dart';

/// Screen 03: Upgraded Navigation Side Drawer with all AntiGem v2.0 tools.
class NexusNavDrawer extends StatefulWidget {
  const NexusNavDrawer({super.key, required this.onNavigate});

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

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.of(context).pop();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final query = _searchCtrl.text.trim().toLowerCase();
    final filteredConvs = provider.conversations
        .where((c) => query.isEmpty || c.title.toLowerCase().contains(query))
        .toList();

    return Drawer(
      width: MediaQuery.of(context).size.width.clamp(284.0, 326.0),
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 12),
              child: Row(
                children: [
                  const NexusLogo(size: 36, withContainer: false),
                  const SizedBox(width: 10),
                  const Text(
                    'Nexus AI',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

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
                      padding: EdgeInsets.symmetric(vertical: 12),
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
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search chats...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  filled: true,
                  fillColor: AppColors.background,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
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
            const SizedBox(height: 8),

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
                    ),
                    onTap: () => setState(() => _showRecents = !_showRecents),
                  ),
                  if (_showRecents)
                    ...filteredConvs.take(4).map((conv) {
                      final active = conv.id == provider.activeConversationId &&
                          provider.selectedNavIndex == 0;
                      return Padding(
                        padding: const EdgeInsets.only(left: 14, right: 6, bottom: 2),
                        child: Material(
                          color: active
                              ? AppColors.surfaceIndigoTint
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            title: Text(
                              conv.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.8,
                                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                color: active
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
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
                    }),
                  const Divider(height: 16),
                  const _SectionHeader('WORKSPACE'),
                  _DrawerNavTile(
                    icon: Icons.smart_toy_outlined,
                    label: '5 Agents & Accounts',
                    onTap: () => _pushScreen(context, const AgentsScreen()),
                  ),
                  _DrawerNavTile(
                    icon: Icons.groups_outlined,
                    label: 'AI Teams',
                    onTap: () => _pushScreen(context, const TeamsScreen()),
                  ),
                  _DrawerNavTile(
                    icon: Icons.mic_none_rounded,
                    label: 'Jarvis Voice',
                    onTap: () => _pushScreen(context, const JarvisScreen()),
                  ),
                  _DrawerNavTile(
                    icon: Icons.language_rounded,
                    label: 'Built-in Browser',
                    onTap: () => _pushScreen(context, const BrowserScreen()),
                  ),
                  const Divider(height: 16),
                  const _SectionHeader('BUILD & TOOLS'),
                  _DrawerNavTile(
                    icon: Icons.terminal_rounded,
                    label: 'IDE, Terminal & Git',
                    selected: provider.selectedNavIndex == 1,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(1);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.history_rounded,
                    label: 'Project Checkpoints',
                    onTap: () => _pushScreen(context, const CheckpointsScreen()),
                  ),
                  _DrawerNavTile(
                    icon: Icons.extension_outlined,
                    label: 'Apps, MCP & Skills',
                    selected: provider.selectedNavIndex == 2,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(2);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.note_alt_outlined,
                    label: 'Notes & To-Dos',
                    onTap: () => _pushScreen(context, const NotesScreen()),
                  ),
                  _DrawerNavTile(
                    icon: Icons.lock_outline_rounded,
                    label: 'Private Space Vault',
                    onTap: () => _pushScreen(context, const PrivateSpaceScreen()),
                  ),
                  const Divider(height: 16),
                  _DrawerNavTile(
                    icon: Icons.psychology_outlined,
                    label: 'Memory & Voice',
                    selected: provider.selectedNavIndex == 3,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(3);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.settings_outlined,
                    label: 'Settings & Remote',
                    selected: provider.selectedNavIndex == 4,
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onNavigate(4);
                    },
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.borderSoft)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.surfaceIndigoTint,
                    child: Text(
                      provider.user?.initials ?? 'N',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Sync: Antigravity Hub',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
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
                                  : 'Tap Settings to link',
                              style: TextStyle(
                                fontSize: 11.5,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
          color: AppColors.textMuted,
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
      margin: const EdgeInsets.symmetric(vertical: 1.5),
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
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          leading: Icon(
            icon,
            size: 20,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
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
