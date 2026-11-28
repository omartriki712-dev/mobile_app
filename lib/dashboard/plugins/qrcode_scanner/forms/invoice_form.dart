import 'dart:developer' as developer;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:provider/provider.dart';

class InvoiceForm extends StatefulWidget {
  const InvoiceForm({
    super.key,
    required this.categories,
    required this.suppliers,
    this.initialInvoice,
    this.initialData,
  });

  final List<Category> categories;
  final List<Supplier> suppliers;
  final Receipt? initialInvoice;
  final Map<String, dynamic>? initialData;

  @override
  State<InvoiceForm> createState() => _InvoiceFormState();
}

class _InvoiceFormState extends State<InvoiceForm> {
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
  late InvoicesActions _invoiceService;
  DateTime? selectedDate;
  int? _id;
  final List<String> options = ['16%', '5%', '8%', '0%'];

  late List<Category> _currentCategories;
  late List<Supplier> _currentSuppliers;

  @override
  void initState() {
    super.initState();
    _invoiceService = context.read<InvoicesActions>();
    _currentCategories = List.from(widget.categories);
    _currentSuppliers = List.from(widget.suppliers);
    _initializeFields();
    _totalController.addListener(_recalculateAmounts);
    _vatRateController.addListener(_recalculateAmounts);
  }

  void _recalculateAmounts() {
    final total = double.tryParse(_totalController.text);
    final vatRate = double.tryParse(
      _vatRateController.text.replaceAll('%', ''),
    );
    if (total == null || vatRate == null || vatRate <= -100) return;

    final netAmount =
        ((total / (1 + vatRate * 0.01)) * 100).truncateToDouble() / 100;
    _netAmountController.text = netAmount.toStringAsFixed(2);
    _vatController.text = (total - netAmount).toStringAsFixed(2);
  }

  void _initializeFields() {
    final invoice = widget.initialInvoice;
    if (invoice != null) {
      _id = invoice.id;
      _controlInvoiceNumber.text = invoice.controlledInvoiceNumber ?? '';
      _traderSystemInvoiceNumber.text = invoice.traderSystemInvoiceNumber ?? '';
      selectedDate = invoice.dateInvoice;
      _dateController.text = DateFormat(
        'yyyy/MM/dd',
      ).format(invoice.dateInvoice);
      _supplierController.text = invoice.supplier.name;
      _categoryController.text = invoice.category.name;
      _totalController.text = invoice.totalAmount.toString();
      _netAmountController.text = invoice.netAmount.toString();
      _vatController.text = invoice.vat.toString();
      final formattedVatRate = '${invoice.vatRate}%';
      if (!options.contains(formattedVatRate)) {
        options.insert(0, formattedVatRate);
      }
      _vatRateController.text = formattedVatRate;
      _currencyController.text = invoice.currency;
      _paymentMethodController.text = invoice.paymentMethod;
      _referenceMobileMoney.text = invoice.mPesaReference ?? '';
      _notesController.text = invoice.notes ?? '';
      return;
    }

    final data = widget.initialData;
    if (data == null) return;

    _id = int.tryParse(data['id']?.toString() ?? '');
    _controlInvoiceNumber.text =
        data['controlledInvoiceNumber']?.toString() ??
        data['controlInvoiceNumber']?.toString() ??
        data['controlled_invoice_number']?.toString() ??
        '';
    _traderSystemInvoiceNumber.text =
        data['traderInvoiceNumber']?.toString() ??
        data['traderSystemInvoiceNumber']?.toString() ??
        data['trader_invoice_number']?.toString() ??
        '';

    final rawDate =
        data['dateInvoice']?.toString() ??
        data['date']?.toString() ??
        data['date_invoice']?.toString();
    if (rawDate != null) {
      selectedDate =
          DateTime.tryParse(rawDate) ??
          DateFormat('yyyy/MM/dd').tryParse(rawDate) ??
          DateFormat('dd/MM/yyyy').tryParse(rawDate);
      if (selectedDate != null) {
        _dateController.text = DateFormat('yyyy/MM/dd').format(selectedDate!);
      }
    }

    final rawVatRate =
        data['tva']?.toString() ??
        data['vatRate']?.toString() ??
        data['vat_rate']?.toString();
    if (rawVatRate != null) {
      final formattedVatRate = rawVatRate.contains('%')
          ? rawVatRate
          : '$rawVatRate%';
      if (!options.contains(formattedVatRate)) {
        options.insert(0, formattedVatRate);
      }
      _vatRateController.text = formattedVatRate;
    }

    _totalController.text =
        data['totalAmount']?.toString() ??
        data['total_amount']?.toString() ??
        data['total']?.toString() ??
        '';
    _netAmountController.text =
        data['netAmount']?.toString() ?? data['net_amount']?.toString() ?? '';
    _vatController.text = data['vat']?.toString() ?? '';
    _supplierController.text = _relatedName(data['supplier']);
    _categoryController.text = _relatedName(data['category']);
    _notesController.text = data['notes']?.toString() ?? '';
    _currencyController.text = data['currency']?.toString() ?? '';
    _paymentMethodController.text =
        data['paymentMethod']?.toString() ??
        data['payment_method']?.toString() ??
        '';
    _referenceMobileMoney.text =
        data['mPesaReference']?.toString() ??
        data['mpesa_reference']?.toString() ??
        '';
  }

  String _relatedName(dynamic value) {
    if (value is Map) return value['name']?.toString() ?? '';
    return value?.toString() ?? '';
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

  Future<void> _showAddDialog({required bool isCategory}) async {
    final nameController = TextEditingController();
    final title = isCategory ? 'Add New Category' : 'Add New Supplier';
    final label = isCategory ? 'Category Name' : 'Supplier Name';

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final text = nameController.text.trim();
                if (text.isNotEmpty) {
                  Navigator.pop(context, text);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty && mounted) {
      try {
        if (isCategory) {
          final catAction = context.read<CategoriesActions>();
          final newCat = await catAction.createCategory(Category(name: result));
          setState(() {
            _currentCategories.add(newCat);
            _categoryController.text = newCat.name;
          });
        } else {
          final supAction = context.read<SuppliersActions>();
          final newSup = await supAction.createSupplier(Supplier(name: result));
          setState(() {
            _currentSuppliers.add(newSup);
            _supplierController.text = newSup.name;
          });
        }
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('$result added successfully')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Failed to add $result: $e')));
        }
      }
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
      final promise = _id != null
          ? _invoiceService.updateInvoice(
              Receipt(
                id: _id,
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
        if (data == null || data['status'] != null) {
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
    super.dispose();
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
    bool isCategory = false,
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
              final query = textEditingValue.text.toLowerCase();
              if (query.isEmpty) {
                return options;
              }
              return options.where((String option) {
                return option.toLowerCase().contains(query);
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
            optionsViewBuilder: (context, onSelected, filteredOptions) {
              final query = controller.text.trim();
              final exactMatch = filteredOptions.any(
                (opt) => opt.toLowerCase() == query.toLowerCase(),
              );
              final showAddButton = query.isNotEmpty && !exactMatch;

              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4.0,
                  borderRadius: BorderRadius.circular(12),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: filteredOptions.length + (showAddButton ? 1 : 0),
                    itemBuilder: (BuildContext context, int index) {
                      if (index < filteredOptions.length) {
                        final String option = filteredOptions.elementAt(index);
                        return ListTile(
                          title: Text(option),
                          onTap: () {
                            onSelected(option);
                          },
                        );
                      } else {
                        return ListTile(
                          leading: const Icon(
                            Icons.add_circle,
                            color: Colors.blue,
                          ),
                          title: Text(
                            'Add "$query"',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () {
                            _showAddDialog(isCategory: isCategory);
                          },
                        );
                      }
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
    return SafeArea(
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
                      'Supplier',
                      _supplierController,
                      _currentSuppliers
                          .map((supplier) => supplier.name)
                          .toList(),
                      isCategory: false,
                    ),

                    buildAutocompleteField(
                      'Category',
                      _categoryController,
                      required: true,
                      _currentCategories
                          .map((category) => category.name)
                          .toList(),
                      isCategory: true,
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
                    buildDropdownField('Currency', _currencyController, [
                      'US Dollar \$',
                      'Kenyan Shillings (KES)',
                      'Euro (€)',
                    ], required: true),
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
