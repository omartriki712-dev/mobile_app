import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/invoice_autocomplete_field.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/invoice_circle_button.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/invoice_dropdown_field.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/invoice_input_field.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/viewmodels/invoice_form_view_model.dart';
import 'package:provider/provider.dart';

class InvoiceForm extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<InvoiceFormViewModel>(
      create: (context) => InvoiceFormViewModel(
        invoicesActions: context.read<InvoicesActions>(),
        categoriesActions: context.read<CategoriesActions>(),
        suppliersActions: context.read<SuppliersActions>(),
        categories: categories,
        suppliers: suppliers,
        initialInvoice: initialInvoice,
        initialData: initialData,
      ),
      child: const _InvoiceFormView(),
    );
  }
}

class _InvoiceFormView extends StatelessWidget {
  const _InvoiceFormView();

  Future<void> _pickDate(
    BuildContext context,
    InvoiceFormViewModel viewModel,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && context.mounted) {
      viewModel.setSelectedDate(picked);
    }
  }

  Future<void> _showAddDialog(
    BuildContext context,
    InvoiceFormViewModel viewModel, {
    required bool isCategory,
  }) async {
    final nameController = TextEditingController();
    final title = isCategory ? 'Add New Category' : 'Add New Supplier';
    final label = isCategory ? 'Category Name' : 'Supplier Name';
    String? result;

    try {
      result = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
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
                if (text.isNotEmpty) Navigator.pop(context, text);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      );
    } finally {
      nameController.dispose();
    }

    if (result == null || result.isEmpty || !context.mounted) return;

    try {
      final added = isCategory
          ? await viewModel.addCategory(result)
          : await viewModel.addSupplier(result);
      if (!added || !context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$result added successfully')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add $result: $error')));
    }
  }

  Future<void> _save(
    BuildContext context,
    InvoiceFormViewModel viewModel,
  ) async {
    final saved = await viewModel.save();
    if (!context.mounted) return;

    if (saved) {
      Navigator.of(
        context,
      ).pushNamed('/dashboard/plugins/qrcode-scanner/invoices');
      return;
    }

    if (viewModel.saveError != null) {
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Error'),
          content: Text(viewModel.saveError!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<InvoiceFormViewModel>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: viewModel.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InvoiceCircleButton(
                      icon: Icons.image,
                      onPressed: () {
                        developer.log('Gallery tapped', name: 'form_screen');
                      },
                    ),
                    InvoiceCircleButton(
                      icon: Icons.camera_alt,
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushNamed('/dashboard/plugins/qrcode-scanner/scan');
                      },
                      isPrimary: true,
                    ),
                    InvoiceCircleButton(
                      icon: Icons.settings_overscan,
                      onPressed: () {
                        developer.log('Settings tapped', name: 'form_screen');
                      },
                    ),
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
                    InvoiceInputField(
                      label: 'Controlled Invoice Number',
                      controller: viewModel.controlledInvoiceNumberController,
                    ),
                    InvoiceInputField(
                      label: 'trader System Invoice Number',
                      controller: viewModel.traderSystemInvoiceNumberController,
                    ),
                    InvoiceInputField(
                      label: 'Date',
                      controller: viewModel.dateController,
                      required: true,
                      readOnly: true,
                      onTap: () => _pickDate(context, viewModel),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: InvoiceInputField(
                            label: 'Total Amount',
                            controller: viewModel.totalController,
                            required: true,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InvoiceAutocompleteField(
                            label: 'Vat Rate (%)',
                            controller: viewModel.vatRateController,
                            options: viewModel.vatRateOptions,
                            onAddRequested: () => _showAddDialog(
                              context,
                              viewModel,
                              isCategory: false,
                            ),
                            required: true,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: InvoiceInputField(
                            label: 'Net Amount',
                            controller: viewModel.netAmountController,
                            required: true,
                            readOnly: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InvoiceInputField(
                            label: 'VAT',
                            controller: viewModel.vatController,
                            required: true,
                            readOnly: true,
                          ),
                        ),
                      ],
                    ),
                    InvoiceAutocompleteField(
                      label: 'Supplier',
                      controller: viewModel.supplierController,
                      options: viewModel.suppliers
                          .map((supplier) => supplier.name)
                          .toList(),
                      onAddRequested: () =>
                          _showAddDialog(context, viewModel, isCategory: false),
                    ),
                    InvoiceAutocompleteField(
                      label: 'Category',
                      controller: viewModel.categoryController,
                      options: viewModel.categories
                          .map((category) => category.name)
                          .toList(),
                      onAddRequested: () =>
                          _showAddDialog(context, viewModel, isCategory: true),
                      required: true,
                    ),
                    InvoiceDropdownField(
                      label: 'Payment Method',
                      controller: viewModel.paymentMethodController,
                      options: const ['M-PESA', 'Credit Card', 'Cash'],
                      required: true,
                      onChanged: viewModel.setPaymentMethod,
                    ),
                    if (viewModel.paymentMethodController.text == 'M-PESA')
                      InvoiceInputField(
                        label: 'M-PESA reference',
                        controller: viewModel.mpesaReferenceController,
                        required: true,
                      ),
                    InvoiceDropdownField(
                      label: 'Currency',
                      controller: viewModel.currencyController,
                      options: const [
                        'US Dollar \$',
                        'Kenyan Shillings (KES)',
                        'Euro (€)',
                      ],
                      required: true,
                      onChanged: viewModel.setCurrency,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Notes'),
                        const SizedBox(height: 4),
                        TextField(
                          controller: viewModel.notesController,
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
                        onPressed: viewModel.isSaving
                            ? null
                            : () => _save(context, viewModel),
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
}
