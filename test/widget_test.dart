import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexus_ai/main.dart';
import 'package:nexus_ai/state/nexus_provider.dart';

void main() {
  testWidgets('Nexus AI renders redesigned Auth, one-click browser connect, and bottom nav', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final provider = NexusProvider();
    await provider.init();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const NexusAiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Screen 01: Redesigned Auth & Onboarding
    expect(find.text('Nexus AI'), findsOneWidget);
    expect(find.text('Connect Antigravity Engine'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);

    // Open one-click Antigravity Browser Sign-In sheet
    await tester.tap(find.text('Connect Antigravity Engine'));
    await tester.pumpAndSettle();
    expect(find.text('Open Browser & Sign in with Google'), findsOneWidget);
    expect(find.text('Permissions Requested'), findsOneWidget);
    NavigatorState navigator = tester.state(find.byType(Navigator).first);
    navigator.pop();
    await tester.pumpAndSettle();

    // Quick sign in and verify Chat Workspace + Bottom Nav
    await tester.ensureVisible(find.text('Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google'));
    await tester.pumpAndSettle();

    expect(find.text('Antigravity Agent v2.0'), findsOneWidget);
    expect(find.text('Read Aloud (TTS)'), findsOneWidget);
    expect(find.text('Apps'), findsOneWidget);

    // Navigate to Connected Apps tab and verify one-click Connect button
    await tester.tap(find.text('Apps'));
    await tester.pumpAndSettle();

    expect(find.text('One-Click Dev Stack'), findsOneWidget);
    expect(find.text('Manage'), findsWidgets);
    await tester.drag(find.byType(ListView).last, const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Connect'), findsWidgets);
  });
}
