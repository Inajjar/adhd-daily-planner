import 'package:adhd_daily_planner/firebase/core/firebase_bootstrap.dart';
import 'package:adhd_daily_planner/services/iap_service.dart';
import 'package:adhd_daily_planner/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('free users get real micro-steps, never an upgrade message', () {
    final appState = AppState(
      firebaseBootstrap: FirebaseBootstrap(),
      iapService: IAPService(),
    );

    expect(appState.hasPremium, isFalse);
    final steps = appState.generateMicroSteps('Reply to email');
    expect(steps, isNotEmpty);
    expect(steps.join(' ').toLowerCase(), isNot(contains('upgrade')));
    expect(
      appState.overwhelmedMicroStep.toLowerCase(),
      isNot(contains('upgrade')),
    );
  });
}
