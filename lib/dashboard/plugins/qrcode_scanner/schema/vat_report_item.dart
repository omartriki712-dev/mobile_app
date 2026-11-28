class VatReportItem {
  final String month;
  final double vat;

  VatReportItem({
    required this.month,
    required this.vat,
  });

  factory VatReportItem.fromJson(Map<String, dynamic> json) {
    return VatReportItem(
      month: json['month'] ?? '',
      vat: (json['vat'] ?? 0).toDouble(),
    );
  }
}
