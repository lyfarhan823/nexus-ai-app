import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexus_ai/main.dart';
import 'package:nexus_ai/state/nexus_provider.dart';
import 'package:nexus_ai/state/workspace_hub_provider.dart';

void main() {
  testWidgets('Nexus AI v2.0 renders Auth, one-click connect, bottom nav, MCP/Skills & IDE', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final provider = NexusProvider();
    final hub = WorkspaceHubProvider();
    await provider.init();
    await hub.init();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: hub),
        ],
        child: const NexusAiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Screen 01: Auth & Onboarding
    expect(find.text('Nexus AI'), findsOneWidget);
    expect(find.text('Connect Antigravity Engine'), findsOneWidget);

    // Open one-click Antigravity Browser Sign-In sheet
    await tester.tap(find.text('Connect Antigravity Engine'));
    await tester.pumpAndSettle();
    expect(find.text('Open Browser & Sign in with Google'), findsOneWidget);
    final NavigatorState navigator = tester.state(find.byType(Navigator).first);
    navigator.pop();
    await tester.pumpAndSettle();

    // Quick sign in and verify Chat Workspace + Bottom Nav
    await tester.ensureVisible(find.text('Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google'));
    await tester.pumpAndSettle();

    expect(find.text('Antigravity Agent v2.0'), findsOneWidget);
    expect(find.text('Apps'), findsOneWidget);
    expect(find.text('IDE'), findsOneWidget);

    // Verify Apps / MCP / Skills tabs
    await tester.tap(find.text('Apps'));
    await tester.pumpAndSettle();
    expect(find.text('Dev Apps'), findsOneWidget);
    expect(find.text('MCP'), findsWidgets);
    expect(find.text('Skills'), findsWidgets);

    await tester.tap(find.text('MCP').last);
    await tester.pumpAndSettle();
    expect(find.text('Browser MCP'), findsOneWidget);

    // Verify IDE Terminal / Editor / Git tabs
    await tester.tap(find.text('IDE'));
    await tester.pumpAndSettle();
    expect(find.text('Editor'), findsOneWidget);
  });
}
