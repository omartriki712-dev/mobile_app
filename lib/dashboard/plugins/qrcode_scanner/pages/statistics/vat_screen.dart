import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/vat_report_item.dart';
import 'package:mobile_app/services/vat_report_service.dart';
import 'package:mobile_app/widgets/month_year_picker.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/skeletons/vat_report_skeleton.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

class VatScreen extends StatefulWidget {
  const VatScreen({super.key});

  @override
  State<VatScreen> createState() => _VatScreenState();
}

class _VatScreenState extends State<VatScreen> {
  DateTime _selectedDate = DateTime.now();
  int _selectedIndex = 1; // 0: Monthly, 1: Semester, 2: Per Year
  Future<List<VatReportItem>>? _vatFuture;

  final Map<int, String> _reportTypes = {
    0: 'monthly',
    1: 'semester',
    2: 'yearly',
  };

  @override
  void initState() {
    super.initState();
    _loadVatReport();
  }

  void _loadVatReport() {
    final service = Provider.of<VatReportService>(context, listen: false);
    final type = _reportTypes[_selectedIndex] ?? 'yearly';

    // Only include month if not yearly
    final month = type != 'yearly' ? _selectedDate.month : null;

    setState(() {
      _vatFuture = service.getVatReport(
        type: type,
        year: _selectedDate.year,
        month: month,
      );
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return MonthYearPicker(initialDate: _selectedDate);
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadVatReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<VatReportItem>>(
      future: _vatFuture,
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
                _buildPeriodSelector(),
                const SizedBox(height: 20),
                if (_selectedIndex != 2)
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
                            DateFormat('MMMM yyyy').format(_selectedDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 30),
                _buildVatCard(
                  NumberFormat.currency(locale: 'en_US', symbol: '\$'),
                  totalVat,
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
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ToggleButtons(
        isSelected: [
          _selectedIndex == 0,
          _selectedIndex == 1,
          _selectedIndex == 2,
        ],
        onPressed: (int index) {
          setState(() {
            _selectedIndex = index;
          });
          _loadVatReport();
        },
        borderRadius: BorderRadius.circular(10),
        selectedColor: const Color(0xFF0052FF),
        color: const Color(0xFF6B7280),
        fillColor: Colors.white,
        renderBorder: false,
        constraints: BoxConstraints.expand(
          width: (MediaQuery.of(context).size.width - 48) / 3,
          height: 48,
        ),
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: Text('Monthly'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: Text('Semester'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: Text('Per Year'),
          ),
        ],
      ),
    );
  }

  Widget _buildVatCard(NumberFormat formatCurrency, double amount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Total VAT to Claim Back',
            style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 8),
          Text(
            formatCurrency.format(amount),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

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
