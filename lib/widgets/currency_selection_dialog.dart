import 'package:material_ui/material_ui.dart';

Future<String?> showCurrencySelectionDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      return SimpleDialog(
        title: const Text('Select Currency'),
        children: <Widget>[
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context, 'USD');
            },
            child: const Text('Dollar (\$)'),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context, 'KES');
            },
            child: const Text('Kenyan Shillings (KES)'),
          ),
        ],
      );
    },
  );
}
