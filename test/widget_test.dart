import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saffron_table/widgets/app_state_view.dart';

void main() {
  testWidgets('retry action is available and calls its callback', (
    WidgetTester tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppStateView(
            icon: Icons.wifi_off_rounded,
            title: 'Connection lost',
            message: 'Check your internet connection.',
            actionLabel: 'Retry',
            onAction: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Connection lost'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
