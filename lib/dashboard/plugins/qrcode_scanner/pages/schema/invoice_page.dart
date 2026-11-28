import '../../schema/receipt.dart';

class InvoicePage {
  final List<Receipt> items;
  final int currentPage;
  final int pageSize;
  final bool hasMore;

  const InvoicePage({
    required this.items,
    required this.currentPage,
    required this.pageSize,
    required this.hasMore,
  });
}
