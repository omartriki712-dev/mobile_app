import '../../../../../schema/serializer_utils.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/expense.dart';

class ExpensePage {
  final List<Expense> items;
  final int currentPage;
  final int pageSize;
  final bool hasMore;

  const ExpensePage({
    required this.items,
    required this.currentPage,
    required this.pageSize,
    required this.hasMore,
  });

  factory ExpensePage.fromJson(
    dynamic json, {
    required int requestedPage,
    required int requestedPageSize,
  }) {
    if (json is Iterable) {
      final items = _parseItems(json);
      return ExpensePage(
        items: items,
        currentPage: requestedPage,
        pageSize: requestedPageSize,
        hasMore: items.length == requestedPageSize,
      );
    }
    if (json is! Map) {
      throw const FormatException(
        'Expected expenses endpoint to return a list or paginated object.',
      );
    }

    final payload = Map<String, dynamic>.from(json);
    final rawItems =
        payload['instances'] ??
        payload['results'] ??
        payload['items'] ??
        payload['data'];
    if (rawItems is! Iterable) {
      throw const FormatException(
        'Expected paginated expenses response to contain a results list.',
      );
    }

    final items = _parseItems(rawItems);
    final currentPage =
        asInt(payload['current_page'] ?? payload['page']) ?? requestedPage;
    final pageSize = asInt(payload['page_size']) ?? requestedPageSize;
    final totals = payload['totals'];
    final count = asInt(
      payload['count'] ?? (totals is Map ? totals['total'] : null),
    );
    final rawNext = payload['next'] ?? payload['next_url'];
    final hasMore = rawNext != null
        ? rawNext != false && rawNext.toString().isNotEmpty
        : payload['has_next'] as bool? ??
              (count != null
                  ? currentPage * pageSize < count
                  : items.length == pageSize);

    return ExpensePage(
      items: items,
      currentPage: currentPage,
      pageSize: pageSize,
      hasMore: hasMore,
    );
  }
}

List<Expense> _parseItems(Iterable items) => items
    .map((item) => Expense.fromJson(Map<String, dynamic>.from(item as Map)))
    .toList();
