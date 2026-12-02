// Drives the app through the screens used for App Store screenshots.
// Run through store/capture_screenshots.sh: each "SHOT:<name>" line printed
// here makes the script take a simulator screenshot, then the test waits.
import 'package:adhd_daily_planner/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> settle(WidgetTester tester, [int seconds = 2]) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester, 2);
    // ignore: avoid_print
    print('SHOT:$name');
    await settle(tester, 3);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).hitTestable();
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await settle(tester, 1);
    }
    await tester.tap(finder.first);
    await settle(tester, 2);
  }

  Future<void> skipTutorial(WidgetTester tester) async {
    await settle(tester, 2);
    final skip = find.text('Skip').hitTestable();
    if (skip.evaluate().isNotEmpty) {
      await tester.tap(skip.first);
      await settle(tester, 2);
    }
  }

  testWidgets('store screenshots', (tester) async {
    app.main();
    await settle(tester, 8);

    // Onboarding: intro -> pick one -> brain dump -> plan.
    await tapText(tester, 'Start');
    await tapText(tester, 'Daily Planning');
    await tapText(tester, 'Next');
    await shot(tester, '01_braindump');
    await tapText(tester, 'Next');
    await settle(tester, 3);
    await shot(tester, '02_plan');
    await tapText(tester, 'Add');
    await settle(tester, 6);
    await skipTutorial(tester);

    // Today with the AI plan unlocked.
    await settle(tester, 4);
    await shot(tester, '03_today');

    // Routines tab, then back to Today.
    await tapText(tester, 'Routines');
    await skipTutorial(tester);
    await shot(tester, '06_routines');
    await tapText(tester, 'Today');

    // Overwhelmed: one task, one tiny step.
    await tester.scrollUntilVisible(find.text('Overwhelmed'), 200);
    await tapText(tester, 'Overwhelmed');
    await skipTutorial(tester);
    await settle(tester, 4);
    await shot(tester, '04_overwhelmed');

    // Focus timer from the suggested task.
    await tapText(tester, 'Start this task');
    await skipTutorial(tester);
    // Let the timer run a little so it doesn't sit at the full time.
    await settle(tester, 12);
    await shot(tester, '05_focus');
  });
}
