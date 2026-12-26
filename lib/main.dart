import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/account_settings_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/chat_workspace_screen.dart';
import 'screens/connectors_screen.dart';
import 'screens/memories_voice_screen.dart';
import 'screens/terminal_screen.dart';
import 'state/nexus_provider.dart';
import 'state/workspace_hub_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/nav_drawer.dart';
import 'widgets/nexus_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NexusProvider()..init()),
        ChangeNotifierProvider(create: (_) => WorkspaceHubProvider()..init()),
      ],
      child: const NexusAiApp(),
    ),
  );
}

class NexusAiApp extends StatelessWidget {
  const NexusAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexus AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      home: const _RootGate(),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NexusProvider>();
    final hub = context.watch<WorkspaceHubProvider>();

    if (!provider.isReady || !hub.isReady) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NexusLogo(size: 80, withGlow: true),
              SizedBox(height: 18),
              Text(
                'Nexus AI',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 16),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!provider.isAuthenticated) {
      return const AuthScreen();
    }

    return const _MainShell();
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _navigate(int index) {
    context.read<NexusProvider>().setNavIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final index = context.watch<NexusProvider>().selectedNavIndex;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: NexusNavDrawer(onNavigate: _navigate),
      body: IndexedStack(
        index: index,
        children: [
          ChatWorkspaceScreen(
            onOpenDrawer: _openDrawer,
            onOpenTerminal: () => _navigate(1),
            onOpenConnectors: () => _navigate(2),
          ),
          TerminalScreen(onOpenDrawer: _openDrawer),
          ConnectorsScreen(onOpenDrawer: _openDrawer),
          MemoriesVoiceScreen(onOpenDrawer: _openDrawer),
          AccountSettingsScreen(onOpenDrawer: _openDrawer),
        ],
      ),
      bottomNavigationBar: _LightBottomNav(
        selectedIndex: index,
        onSelect: _navigate,
      ),
    );
  }
}

class _LightBottomNav extends StatelessWidget {
  const _LightBottomNav({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<({IconData icon, IconData activeIcon, String label})>
      _items = [
    (
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      label: 'Chat',
    ),
    (
      icon: Icons.terminal_rounded,
      activeIcon: Icons.terminal_rounded,
      label: 'IDE',
    ),
    (
      icon: Icons.hub_outlined,
      activeIcon: Icons.hub_rounded,
      label: 'Apps',
    ),
    (
      icon: Icons.psychology_outlined,
      activeIcon: Icons.psychology_rounded,
      label: 'Memory',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.borderSoft)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final active = selectedIndex == i;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.surfaceIndigoTint
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          active ? item.activeIcon : item.icon,
                          size: 21,
                          color: active
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: active
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: active
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
