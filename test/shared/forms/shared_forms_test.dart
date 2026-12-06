import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/forms/autocomplete.dart';
import 'package:mobile_app/shared/forms/input.dart';
import 'package:mobile_app/shared/forms/select.dart';

void main() {
  testWidgets('input field displays required validation', (tester) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: const InputField(label: 'Name', required: true),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);
  });

  testWidgets('autocomplete filters and selects an option', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AutocompleteField<String>(
            label: 'Fruit',
            controller: controller,
            optionsBuilder: (value) => ['Apple', 'Banana'].where(
              (option) =>
                  option.toLowerCase().contains(value.text.toLowerCase()),
            ),
            displayStringForOption: (option) => option,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'app');
    await tester.pumpAndSettle();
    expect(find.text('Apple'), findsOneWidget);

    await tester.tap(find.text('Apple').last);
    await tester.pumpAndSettle();
    expect(controller.text, 'Apple');
  });

  testWidgets('select field reports the chosen value', (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SelectField<String>(
            label: 'Status',
            value: null,
            options: const [
              SelectOption(value: 'open', label: 'Open'),
              SelectOption(value: 'closed', label: 'Closed'),
            ],
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Closed').last);
    await tester.pumpAndSettle();

    expect(selected, 'closed');
  });
}
