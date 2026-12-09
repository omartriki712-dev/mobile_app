import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/components/vat_card.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/components/vat_period_selector.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/vat_report_item.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/view_models/vat_screen_viewmodel.dart';
import 'package:mobile_app/services/vat_report_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/components/month_year_picker.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/skeletons/vat_report_skeleton.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

class VatScreen extends StatefulWidget {
  const VatScreen({super.key});

  @override
  State<VatScreen> createState() => _VatScreenState();
}

class _VatScreenState extends State<VatScreen> {
  late final VatScreenViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VatScreenViewModel(
      vatReportService: context.read<VatReportService>(),
    )..loadVatReport();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return MonthYearPicker(initialDate: _viewModel.selectedDate);
      },
    );

    if (picked != null) _viewModel.selectDate(picked);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) => FutureBuilder<List<VatReportItem>>(
      future: _viewModel.vatFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const VatReportSkeleton();
        }

        final vatItems = snapshot.hasData ? snapshot.data! : <VatReportItem>[];
        final totalVat = vatItems.fold(0.0, (sum, item) => sum + item.vat);

        if (snapshot.hasError) {
          developer.log(
            'Error loading VAT report',
            name: 'VatScreen',
            error: snapshot.error,
          );
        }

        return Container(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                VatPeriodSelector(
                  selectedIndex: _viewModel.selectedIndex,
                  onPressed: _viewModel.selectPeriod,
                ),
                const SizedBox(height: 20),
                if (_viewModel.selectedIndex != 2)
                  InkWell(
                    onTap: () => _pickDate(context),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Selected Date',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            DateFormat(
                              'MMMM yyyy',
                            ).format(_viewModel.selectedDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 30),
                VatCard(
                  formatCurrency: NumberFormat.currency(
                    locale: 'en_US',
                    symbol: '\$',
                  ),
                  amount: totalVat,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.separated(
                    itemCount: vatItems.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final item = vatItems[index];
                      return ListTile(
                        title: Text(item.month),
                        trailing: Text(
                          NumberFormat.currency(
                            locale: 'en_US',
                            symbol: '\$',
                          ).format(item.vat),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                _buildGenerateReportButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _buildGenerateReportButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('VAT report generation coming soon!')),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0052FF),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Generate VAT Report',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
