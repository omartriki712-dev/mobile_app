import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/invoice_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/managers/utils.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/invoice_counts.dart';
import 'package:mobile_app/schema/privacy_policy.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class InvoiceApiRepository extends PaginatedPostTypeCrudManager<Receipt> {
  final ApiClient apiClient;
  final String _endpoint = '/invoices';

  InvoiceApiRepository({required this.apiClient, super.headersProvider})
    : super(
        api: apiClient,
        baseUrl: '/invoices',
        contentType: 'application/json',
        fieldsMapper: const {
          'controlled_invoice_number': {'type': 'string'},
          'trader_invoice_number': {'type': 'string'},
          'date_invoice': {'type': 'date'},
          'total_amount': {'type': 'float'},
          'vat_rate': {'type': 'float'},
          'net_amount': {'type': 'float'},
          'vat': {'type': 'float'},
          'payment_method': {'type': 'string'},
          'mpesa_reference': {'type': 'string'},
          'supplier': {'type': 'string'},
          'category': {'type': 'string'},
          'currency': {'type': 'string'},
          'notes': {'type': 'string'},
        },
        fromJson: Receipt.fromJson,
        toJson: (receipt) => receipt.toJson(),
      );

  Future<InvoicePage> getPage({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
  }) async {
    final result = await paginatedList(
      filter: filter,
      pageSize: pageSize,
      currentPage: currentPage,
    );
    final total = int.tryParse(result.totals['total']?.toString() ?? '');
    return InvoicePage(
      items: result.instances,
      currentPage: currentPage,
      pageSize: pageSize,
      hasMore: total == null
          ? result.instances.length == pageSize
          : currentPage * pageSize < total,
      totals: result.totals,
    );
  }

  Future<List<Receipt>> listAll() async {
    const pageSize = 100;
    final invoices = <Receipt>[];
    var page = 1;
    while (true) {
      final result = await getPage(pageSize: pageSize, currentPage: page);
      invoices.addAll(result.items);
      if (result.items.isEmpty ||
          !result.hasMore ||
          result.items.length < pageSize) {
        return invoices;
      }
      page++;
    }
  }

  Future<Receipt?> getById(int id) async {
    final responseData = await apiClient.get(
      '$_endpoint/$id',
      headers: await getHeaders(),
    );
    if (responseData == null) {
      return null;
    }
    if (responseData is! Map) {
      throw const FormatException(
        'Expected invoice endpoint to return an object.',
      );
    }
    return Receipt.fromJson(Map<String, dynamic>.from(responseData));
  }

  Future<Map<String, dynamic>> createInvoice(Receipt receipt) async {
    final created = await create(receipt);
    return created.toJson();
  }

  Future<Map<String, dynamic>> updateInvoice(Receipt receipt) async {
    final id = receipt.id;
    if (id == null) {
      throw ArgumentError('Cannot update an invoice without its id.');
    }
    final updated = await update(id, receipt);
    return updated.toJson();
  }

  Future<List<InvoiceCountPerDate>> getInvoiceCountsPerDate({
    Map<String, dynamic>? params,
  }) => _getCountList('/invoice_statistics/per_date', params);

  Future<List<InvoiceCountPerMonth>> getInvoiceCountsPerMonth({
    Map<String, dynamic>? params,
  }) => _getCountList('/invoice_statistics/per_month', params);

  Future<List<T>> _getCountList<T>(
    String endpoint,
    Map<String, dynamic>? params,
  ) async {
    final query = params?.map((key, value) => MapEntry(key, value.toString()));
    final uri = Uri(path: endpoint, queryParameters: query);
    final response = await apiClient.get(
      uri.toString(),
      headers: await headersProvider(),
    );
    if (response is! Map || response['results'] is! Iterable) {
      throw FormatException(
        'Expected $endpoint to return an object containing a results list.',
      );
    }
    return (response['results'] as Iterable).map((item) {
      final json = Map<String, dynamic>.from(item as Map);
      if (T == InvoiceCountPerDate) {
        return InvoiceCountPerDate.fromJson(json) as T;
      }
      return InvoiceCountPerMonth.fromJson(json) as T;
    }).toList();
  }

  Future<List<int>> getYearsWithData() async {
    final invoices = await listAll();
    return invoices.map((invoice) => invoice.dateInvoice.year).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
  }

  Future<String> exportInvoices(String currency, String type) async {
    // Request storage permission
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      status = await Permission.storage.request();
    }

    // For Android 11+ (API 30+), MANAGE_EXTERNAL_STORAGE might be needed for full access,
    // but for public directories like Documents, standard storage permissions or scoped storage should work.
    // However, permission_handler's storage permission might not be enough on Android 11+ for all files,
    // but for writing to public Documents, it usually requires user interaction or specific handling.
    // Let's try requesting manageExternalStorage if storage is denied or restricted on newer Androids,
    // though Google Play restricts this.
    // A safer bet for "Documents" on Android 10+ is using MediaStore API or Storage Access Framework,
    // but Dio download writes to a file path.
    // Let's stick to basic storage permission request first.

    if (status.isGranted ||
        await Permission.manageExternalStorage.request().isGranted) {
      final dio = Dio();
      final dir = await getExternalStoragePublicDirectory(type: 'Documents');
      // Ensure directory exists
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final filePath =
          '${dir.path}/invoices_${DateTime.now().toIso8601String().split('T')[0]}.csv';

      final headers = await getHeaders();
      headers['Accept'] = 'text/csv';

      final url =
          '${apiClient.baseUrl}/export/invoices?currency=$currency&type=$type';

      await dio.download(
        url,
        filePath,
        options: Options(responseType: ResponseType.bytes, headers: headers),
      );

      await OpenFile.open(filePath);

      return filePath;
    } else {
      // Open app settings if permission is permanently denied
      if (status.isPermanentlyDenied) {
        await openAppSettings();
        throw Exception(
          'Storage permission permanently denied. Please enable it in settings.',
        );
      }
      throw Exception('Storage permission not granted');
    }
  }

  Future<Directory> getExternalStoragePublicDirectory({String? type}) async {
    if (Platform.isAndroid) {
      return Directory('/storage/emulated/0/${type ?? ''}');
    } else {
      return await getApplicationDocumentsDirectory();
    }
  }

  Future<PrivacyPolicy> getPrivacyPolicy() async {
    final responseData = await apiClient.get(
      '/privacy-policy',
      headers: await getHeaders(),
    );
    if (responseData != null) {
      return PrivacyPolicy.fromJson(responseData);
    } else {
      throw Exception('Failed to load privacy policy.');
    }
  }
}
