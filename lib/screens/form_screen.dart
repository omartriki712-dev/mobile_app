import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/schema/category.dart';
import 'package:mobile_app/schema/receipt.dart';
import 'package:mobile_app/schema/supplier.dart';
import 'package:mobile_app/services/invoice_service.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

import '../widgets/skeletons/form_skeleton.dart';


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
  final _vatController = TextEditingController();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final _form = GlobalKey<FormState>();
  late InvoiceService _invoiceService;
  DateTime? selectedDate;
  int? id;
  late List<String> categories;
  late List<String> suppliers;
  String netAmount = '';
  List<String> options = ['16%', '5%', '8%', '0%'];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    categories = [];
    suppliers = [];
    _totalController.addListener(() {
      if (_vatRateController.text != '' && _totalController.text != '') {
        dynamic total = double.parse(_totalController.text);
        dynamic tva =
            double.parse(_vatRateController.text.replaceAll('%', '')) * 0.01;
        dynamic netAmount =
            ((total / (1 + tva)) * 100).truncateToDouble() / 100;
        _netAmountController.text = netAmount.toString();
        _vatRateController.text = (total - netAmount).toStringAsFixed(2);
      }
    });

    _vatRateController.addListener(() {
      if (_vatRateController.text != '' && _totalController.text != '') {
        dynamic total = double.parse(_totalController.text);
        dynamic tva =
            double.parse(_vatRateController.text.replaceAll('%', '')) * 0.01;
        dynamic netAmount =
            ((total / (1 + tva)) * 100).truncateToDouble() / 100;
        _netAmountController.text = netAmount.toString();
        _vatController.text = (total - netAmount).toStringAsFixed(2);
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
        selectedDate = picked;
        _dateController.text = DateFormat('yyyy/MM/dd').format(picked);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    _invoiceService = Provider.of<InvoiceService>(context, listen: false);

    if (categories.isEmpty && suppliers.isEmpty) {
      _invoiceService.getFormMetadata()?.then((data) {
        if (mounted) {
          setState(() {
            suppliers = data?['suppliers']
                .toList()
                .map((supplierJson) => supplierJson['name'] as String)
                .whereType<String>()
                .toList();
            categories = data?['categories']
                .toList()
                .map((categoryJson) => categoryJson['name'])
                .whereType<String>()
                .toList();
            _isLoading = false;
          });
        }
      });
    }

    if (args != null) {
      id = double.tryParse(args['id']?.toString() ?? '')?.toInt();

      final rawVat = args['tva']?.toString();
      if (rawVat != null) {
        String formattedVat = rawVat.contains('%') ? rawVat : '$rawVat%';
        if (!options.contains(formattedVat)) {
          options.insert(0, formattedVat);
        }
        _vatRateController.text = formattedVat;
      }

      final rawDate = args['date']?.toString();
      if (rawDate != null) {
        try {
          selectedDate ??= DateFormat('yyyy/MM/dd').parseStrict(rawDate);
          _dateController.text = DateFormat('yyyy/MM/dd').format(selectedDate!);
        } catch (e, s) {
          developer.log(
            'Date parse error',
            name: 'form_screen',
            error: e,
            stackTrace: s,
          );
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
      final date = DateFormat('yyyy/MM/dd').parse(_dateController.text.trim());
      final supplierName = _supplierController.text.trim();
      final netAmount = _netAmountController.text.toString().trim();
      final vatRate = _vatRateController.text.toString().trim().replaceAll(
        '%',
        '',
      );
      final total = _totalController.text.toString().trim();
      final currency = _currencyController.text.trim();
      final category = _categoryController.text.trim();
      final paymentMethod = _paymentMethodController.text.trim();
      final notes = _notesController.text.trim();
      final referenceMobileMoney = _referenceMobileMoney.text.trim();
      final promise = id != null
          ? _invoiceService.updateInvoice(
        Receipt(
          id: id,
          controlledInvoiceNumber: controlInvoiceNumber,
          traderSystemInvoiceNumber: traderSystemInvoiceNumber,
          dateInvoice: date,
          supplier: Supplier(name: supplierName),
          totalAmount: double.tryParse(total)!,
          vat: double.tryParse(_vatController.text.trim())!,
          vatRate: double.tryParse(vatRate)!,
          netAmount: double.tryParse(netAmount)!,
          currency: currency,
          category: Category(name: category),
          notes: notes.toString(),
          mPesaReference: referenceMobileMoney,
          paymentMethod: paymentMethod,
        ),
      )
          : _invoiceService.createInvoice(
        Receipt(
          controlledInvoiceNumber: controlInvoiceNumber,
          traderSystemInvoiceNumber: traderSystemInvoiceNumber,
          dateInvoice: date,
          supplier: Supplier(name: supplierName),
          totalAmount: double.tryParse(total)!,
          vat: double.tryParse(_vatController.text.trim())!,
          vatRate: double.tryParse(vatRate)!,
          netAmount: double.tryParse(netAmount)!,
          currency: currency,
          category: Category(name: category),
          notes: notes.toString(),
          mPesaReference: referenceMobileMoney,
          paymentMethod: paymentMethod,
        ),
      );
      promise.then((data) {
        if (data!['status'] != null) {
          if (mounted) {
            showDialog(
              context: context,
              builder: (_) => const AlertDialog(
                title: Text('Error'),
                content: Text('An error occurred while saving the data.'),
              ),
            );
          }
        } else {
          _dateController.clear();
          _supplierController.clear();
          _netAmountController.clear();
          _vatRateController.clear();
          _totalController.clear();
          _vatController.clear();
          _currencyController.clear();
          _categoryController.clear();
          _paymentMethodController.clear();
          _notesController.clear();
          if (mounted) {
            Navigator.of(context).pushNamed('/list');
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _controlInvoiceNumber.dispose();
    _traderSystemInvoiceNumber.dispose();
    _dateController.dispose();
    _supplierController.dispose();
    _netAmountController.dispose();
    _currencyController.dispose();
    _vatRateController.dispose();
    _totalController.dispose();
    _categoryController.dispose();
    _paymentMethodController.dispose();
    _notesController.dispose();
    _referenceMobileMoney.dispose();
    super.dispose();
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
          height: 60,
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
            Text(label, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            SizedBox(
              height: 60,
              child: DropdownButtonFormField<String>(
                initialValue: selectedValue,
                isExpanded: true,
                hint: Text(
                  placeholder,
                  style: const TextStyle(color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
                items: options.map((value) {
                  return DropdownMenuItem(
                    value: value,
                    child: Text(value, overflow: TextOverflow.ellipsis),
                  );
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
                  fontSize: 16,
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildCircleButton(Icons.image, () {
                        developer.log('Gallery tapped', name: 'form_screen');
                      }),
                      _buildCircleButton(Icons.camera_alt, () {
                        Navigator.of(context).pushNamed('/scan');
                      }, isPrimary: true),
                      _buildCircleButton(Icons.settings_overscan, () {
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
                _isLoading
                    ? const FormSkeleton()
                    : ConstrainedBox(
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
                      Row(
                        children: [
                          Expanded(
                            child: buildInputField(
                              'Net Amount',
                              required: true,
                              readOnly: true,
                              _netAmountController,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: buildInputField(
                              'Total Amount',
                              required: true,
                              _totalController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      buildAutocompleteField(
                        'Supplier',
                        _supplierController,
                        suppliers,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: buildInputField(
                              'VAT',
                              required: true,
                              readOnly: true,
                              _vatController,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: buildAutocompleteField(
                              'Vat Rate (%)',
                              _vatRateController,
                              options,
                              required: true,
                            ),
                          ),
                        ],
                      ),
                      buildAutocompleteField(
                        'Category',
                        _categoryController,
                        required: true,
                        categories,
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
                      ...(_paymentMethodController.text == 'M-PESA'
                          ? [
                        buildInputField(
                          'M-PESA reference',
                          _referenceMobileMoney,
                          required: true,
                        ),
                      ]
                          : []),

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
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: handleSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE0F2F7),
                            foregroundColor: Colors.black,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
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

  Widget _buildCircleButton(
      IconData icon,
      VoidCallback onPressed, {
        bool isPrimary = false,
      }) {
    return Container(
      width: isPrimary ? 50 : 30,
      height: isPrimary ? 50 : 30,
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
