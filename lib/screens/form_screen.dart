import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

import '../data/data_scanned_database.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _controlInvoiceNumber = TextEditingController();
  final _traderSystemInvoiceNumber = TextEditingController();
  final _dateController = TextEditingController();
  final _supplierController = TextEditingController();
  final _netAmountController = TextEditingController();
  final _currencyController = TextEditingController();
  final _vatRateController = TextEditingController();
  final _totalController = TextEditingController();
  final _categoryController = TextEditingController();
  final _paymentMethodController = TextEditingController();
  final _notesController = TextEditingController();
  final _referenceMobileMoney = TextEditingController();
  final _tvaController = TextEditingController();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final _form = GlobalKey<FormState>();
  DateTime? selectedDate;
  int? id;

  String netAmount = '';
  List<String> options = ['16%', '5%', '8%', '0%'];

  @override
  void initState() {
    super.initState();

    _totalController.addListener(() {
      if (_tvaController.text != '' && _totalController.text != '') {
        dynamic total = double.parse(_totalController.text);
        dynamic tva =
            double.parse(_tvaController.text.replaceAll('%', '')) * 0.01;
        dynamic netAmount =
            ((total / (1 + tva)) * 100).truncateToDouble() / 100;
        _netAmountController.text = netAmount.toString();
        _vatRateController.text = (total - netAmount).toStringAsFixed(2);
      }
      // You can also call setState() here if needed
    });

    _tvaController.addListener(() {
      if (_tvaController.text != '' && _totalController.text != '') {
        dynamic total = double.parse(_totalController.text);
        dynamic tva =
            double.parse(_tvaController.text.replaceAll('%', '')) * 0.01;
        dynamic netAmount =
            ((total / (1 + tva)) * 100).truncateToDouble() / 100;
        _netAmountController.text = netAmount.toString();
        _vatRateController.text = (total - netAmount).toStringAsFixed(2);
      }
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked; //DateFormat('yyyy/MM/dd').format(picked);
        _dateController.text = DateFormat('yyyy/MM/dd').format(picked);
      });
    }
  }

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  final args = ModalRoute.of(context)?.settings.arguments as Map?;

  if (args != null) {
    id = double.tryParse(args['id']?.toString() ?? '')?.toInt();

    final rawVat = args['tva']?.toString();
    if (rawVat != null) {
      String formattedVat = rawVat.contains('%') ? rawVat : '$rawVat%';
      if (!options.contains(formattedVat)) {
        options.insert(0, formattedVat);
      }
      _tvaController.text = formattedVat;
    }

    final rawDate = args['date']?.toString();
    if (rawDate != null) {
      try {
        selectedDate ??= DateFormat('yyyy/MM/dd').parseStrict(rawDate);
        _dateController.text = DateFormat('yyyy/MM/dd').format(selectedDate!);
      } catch (e, s) {
        developer.log('Date parse error', name: 'form_screen', error: e, stackTrace: s);
      }
    }

    _traderSystemInvoiceNumber.text = args['traderSystemInvoiceNumber'] ?? '';
    _controlInvoiceNumber.text = args['controlInvoiceNumber'] ?? '';
    _totalController.text = args['total'] ?? '';
    _vatRateController.text = args['vatRate'] ?? '';
    _netAmountController.text = args['netAmount'] ?? '';
    _supplierController.text = args['supplier'] ?? '';
    _categoryController.text = args['category'] ?? '';
    _notesController.text = args['notes'] ?? '';
    _currencyController.text = args['currency'] ?? '';
    _paymentMethodController.text = args['paymentMethod'] ?? '';
  }
}

  Future<void> handleSave() async {
    if (_form.currentState!.validate()) {
      final controlInvoiceNumber = _controlInvoiceNumber.text.trim();
      final traderSystemInvoiceNumber = _traderSystemInvoiceNumber.text.trim();
      final date = _dateController.text.trim().replaceAll('-', '/');
      final supplierName = _supplierController.text.trim();
      final netAmount = _netAmountController.text.toString().trim();
      final tva = _tvaController.text.toString().trim();
      final vatRate = _vatRateController.text.toString().trim();
      final total = _totalController.text.toString().trim();
      final currency = _currencyController.text.trim();
      final category = _categoryController.text.trim();
      final paymentMethod = _paymentMethodController.text.trim();
      final notes = _notesController.text.trim();
      final referenceMobileMoney = _referenceMobileMoney.text.trim();
      try {
        final provider = Provider.of<HiveProvider>(context, listen: false);
        if (id == null) {
          await provider.addData(
            date,
            controlInvoiceNumber,
            traderSystemInvoiceNumber,
            supplierName,
            netAmount,
            currency,
            tva,
            vatRate,
            total,
            category,
            paymentMethod,
            referenceMobileMoney,
            notes,
          );
        } else {
          await provider.updateData(
            id!.toString(),
            date,
            controlInvoiceNumber,
            traderSystemInvoiceNumber,
            supplierName,
            netAmount,
            currency,
            tva,
            vatRate,
            total,
            category,
            paymentMethod,
            referenceMobileMoney,
            notes,
          );
        }
        if (!mounted) return;
        Navigator.of(context).pushNamed('/list');
        _dateController.clear();
        _supplierController.clear();
        _netAmountController.clear();
        _vatRateController.clear();
        _totalController.clear();
        _currencyController.clear();
        _categoryController.clear();
        _paymentMethodController.clear();
        _notesController.clear();
        _tvaController.clear();
      } catch (e, s) {
        if (!mounted) return;
        developer.log(
          'Error saving form',
          name: 'form_screen.handleSave',
          error: e,
          stackTrace: s,
        );
        showDialog(
          context: context,
          builder: (_) => const AlertDialog(
            title: Text('Error'),
            content: Text('An error occurred while saving the data.'),
          ),
        );
      }
    }
  }

  Widget buildInputField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 4),
        SizedBox(
          height: 60, // Reserve space for error message
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            style: const TextStyle(height: 0.7),
            validator: (value) {
              if (required &&
                  (value == null || value.trim().isEmpty) &&
                  !readOnly) {
                return 'This field is required';
              }
              return null;
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[300],
              helperText: readOnly && controller.text.trim() == ''
                  ? 'this field is in read only mode'
                  : '',
              errorStyle: const TextStyle(height: 0.9, fontSize: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 18,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget buildAutocompleteField(
    String label,
    TextEditingController controller,
    List<String> options, {
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 4),
        SizedBox(
          height: 60,
          child: RawAutocomplete<String>(
            textEditingController: controller,
            focusNode: FocusNode(),
            optionsBuilder: (TextEditingValue textEditingValue) {
              return options.where((String option) {
                return option.toLowerCase().contains(
                  textEditingValue.text.toLowerCase(),
                );
              }).toList();
            },
            onSelected: (String selection) {
              controller.text = selection;
            },
            displayStringForOption: (String option) => option,
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
                  if (textEditingController.text != controller.text) {
                    textEditingController.text = controller.text;
                    options.add(controller.text);
                  }
                  return TextFormField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    validator: (value) {
                      if (required && (value == null || value.trim().isEmpty)) {
                        return 'This field is required';
                      }
                      return null;
                    },
                    style: const TextStyle(height: 0.7),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[300],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 18,
                      ),
                    ),
                  );
                },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4.0,
                  borderRadius: BorderRadius.circular(12),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String option = options.elementAt(index);
                      return ListTile(
                        title: Text(option),
                        onTap: () {
                          onSelected(option);
                        },
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget buildDropdownField(
    String label,
    TextEditingController controller,
    List<String> options, {
    String placeholder = 'Select an option',
    ValueChanged<String?>? onChanged,
    bool required = false,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        String? selectedValue = options.contains(controller.text)
            ? controller.text
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            const SizedBox(height: 4),
            SizedBox(
              height: 60, // Reserve space for error message
              child: DropdownButtonFormField<String>(
                initialValue: selectedValue,
                hint: Text(
                  placeholder,
                  style: const TextStyle(color: Colors.grey),
                ),
                items: options.map((value) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedValue = value;
                    controller.text = value ?? '';
                  });
                  if (onChanged != null) {
                    onChanged(value);
                  }
                },
                validator: (value) {
                  if (required && (value == null || value.isEmpty)) {
                    return 'This field is required';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[300],
                  helperText: ' ',
                  // Prevent layout shift
                  errorStyle: const TextStyle(height: 0.9, fontSize: 12),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: -1,
                    horizontal: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  height: 0.5,
                  color: Colors.black,
                ),
                dropdownColor: Colors.white,
                icon: const Icon(Icons.arrow_drop_down),
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Smart Camera'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Camera/Gallery/Settings buttons
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildCircleButton(Icons.image, () {
                        // Handle gallery tap
                        developer.log('Gallery tapped', name: 'form_screen');
                      }),
                      _buildCircleButton(Icons.camera_alt, () {
                        // Handle camera tap
                        Navigator.of(context).pushNamed('/scan');
                      }, isPrimary: true),
                      _buildCircleButton(Icons.settings_overscan, () {
                        // Handle settings tap (e.g., for scan settings)
                        developer.log('Settings tapped', name: 'form_screen');
                      }),
                    ],
                  ),
                ),

                const Text(
                  'Receipt Details',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // Form content
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    children: [
                      buildInputField(
                        'Controlled Invoice Number',
                        _controlInvoiceNumber,
                      ),
                      buildInputField(
                        'trader System Invoice Number',
                        _traderSystemInvoiceNumber,
                      ),
                      buildInputField(
                        'Date',
                        required: true,
                        _dateController,
                        readOnly: true,
                        onTap: _pickDate,
                      ),
                      buildInputField('Supplier Name', _supplierController),
                      Row(
                        children: [
                          Expanded(
                            child: buildInputField(
                              'Total Amount',
                              required: true,
                              _totalController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: buildAutocompleteField(
                              'Vat Rate (%)',
                              _tvaController,
                              options,
                              required: true,
                            ),
                          ),
                        ],
                      ),
                      buildInputField(
                        'Net Amount',
                        required: true,
                        readOnly: true,
                        _netAmountController,
                      ),
                      buildInputField(
                        'VAT',
                        required: true,
                        readOnly: true,
                        _vatRateController,
                      ),
                      buildDropdownField(
                        'Currency',
                        _currencyController,
                        required: true,
                        [
                          "US Dollar (\$)",
                          "Kenyan Shillings (KES)",
                          "Euro (€)",
                        ],
                        placeholder: 'Select Currency',
                        onChanged: (value) {
                          if (value != null) {
                            _currencyController.text = value;
                          }
                        },
                      ),
                      buildDropdownField(
                        'Category',
                        _categoryController,
                        required: true,
                        ['Office', 'Food', 'Transport', 'Entertainment'],
                        placeholder: 'Select category',
                        onChanged: (value) {
                          if (value != null) {
                            _categoryController.text = value;
                          }
                        },
                      ),
                      buildDropdownField(
                        'Payment Method',
                        _paymentMethodController,
                        required: true,
                        ['M-PESA', 'Credit Card', 'Cash'],
                        onChanged: (value) {
                          if (value != null) {
                            _paymentMethodController.text = value;
                          }
                        },
                      ),

                      // Conditionally show M-PESA reference input
                      ...(_paymentMethodController.text == 'M-PESA'
                          ? [
                              buildInputField(
                                'M-PESA reference',
                                _referenceMobileMoney,
                                required: true,
                              ),
                            ]
                          : []),

                      // Notes
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Notes'),
                          const SizedBox(height: 4),
                          TextField(
                            controller: _notesController,
                            maxLines: 5,
                            minLines: 3,
                            keyboardType: TextInputType.multiline,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.grey[300],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 18,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),

                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity, // Make the button full width
                        child: ElevatedButton(
                          onPressed: handleSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE0F2F7), // Light blue background
                            foregroundColor: Colors.black, // Dark text
                            elevation: 0, // No shadow
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16, // Slightly more vertical padding
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30), // Extremely rounded corners
                            ),
                          ),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleButton(IconData icon, VoidCallback onPressed, {bool isPrimary = false}) {
    return Container(
      width: isPrimary ? 70 : 50,  // Larger for primary camera button
      height: isPrimary ? 70 : 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isPrimary ? Theme.of(context).primaryColor : Colors.grey[200],
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: isPrimary ? Colors.white : Colors.black,
          size: isPrimary ? 35 : 24,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
