import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/vat_period_selector.dart';

void main() {
  testWidgets('shows selected period and reports period changes', (
    tester,
  ) async {
    var selectedIndex = -1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VatPeriodSelector(
            selectedIndex: 1,
            onPressed: (index) => selectedIndex = index,
          ),
        ),
      ),
    );

    final toggleButtons = tester.widget<ToggleButtons>(
      find.byType(ToggleButtons),
    );
    expect(toggleButtons.isSelected, [false, true, false]);

    await tester.tap(find.text('Monthly'));
    expect(selectedIndex, 0);
  });
}
