import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/account_settings_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/chat_workspace_screen.dart';
import 'screens/connectors_screen.dart';
import 'screens/memories_voice_screen.dart';
import 'screens/terminal_screen.dart';
import 'state/nexus_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/nav_drawer.dart';
import 'widgets/nexus_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => NexusProvider()..init(),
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

    if (!provider.isReady) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NexusLogo(size: 76, withGlow: true),
              SizedBox(height: 18),
              Text(
                'Nexus AI',
                style: TextStyle(
                  fontSize: 22,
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
          ),
          TerminalScreen(onOpenDrawer: _openDrawer),
          ConnectorsScreen(onOpenDrawer: _openDrawer),
          MemoriesVoiceScreen(onOpenDrawer: _openDrawer),
          AccountSettingsScreen(onOpenDrawer: _openDrawer),
        ],
      ),
    );
  }
}
