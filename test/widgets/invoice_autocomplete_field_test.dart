import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/invoice_autocomplete_field.dart';

void main() {
  testWidgets('invoice autocomplete accepts an external editing controller', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InvoiceAutocompleteField(
            label: 'Category',
            controller: controller,
            options: const ['Food', 'Transport'],
            onAddRequested: () {},
            required: true,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Food');
    await tester.pump();

    expect(controller.text, 'Food');
    expect(tester.takeException(), isNull);
  });
}
