import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nexus_ai/main.dart';
import 'package:nexus_ai/state/nexus_provider.dart';

void main() {
  testWidgets('Nexus AI renders Auth screen and signs into workspace', (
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

    // Screen 01: Auth & Onboarding elements
    expect(find.text('Nexus AI'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with GitHub'), findsOneWidget);
    expect(find.text('Email Login'), findsOneWidget);
    expect(find.text('Connect Antigravity Engine'), findsOneWidget);

    // Sign in with Google mock state and verify Chat Workspace renders
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Antigravity Agent v2.0'), findsOneWidget);
    expect(find.text('Read Aloud (TTS)'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
  });
}
