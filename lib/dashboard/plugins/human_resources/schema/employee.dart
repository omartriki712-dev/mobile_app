import '../../../../schema/serializer_utils.dart';

class Employee {
  const Employee({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.invoiceCount,
    this.phone = '',
    this.hasAccessToMobileApp = false,
    this.imageUrl,
    this.totalScans = 0,
    this.totalNet = 0.0,
    this.totalVat = 0.0,
  });

  final int id;
  final String firstName;
  final String lastName;
  final int invoiceCount;
  final String phone;
  final bool hasAccessToMobileApp;
  final String? imageUrl;
  final int totalScans;
  final double totalNet;
  final double totalVat;

  String get fullName => '$firstName $lastName'.trim();

  factory Employee.fromJson(Map<String, dynamic> json) {
    final id = asInt(json['id']) ?? 0;
    final totalScans = asInt(json['total_scans']) ?? asInt(json['invoices']) ?? 0;
    return Employee(
      id: id,
      firstName: json['firstname']?.toString() ?? json['firstName']?.toString() ?? '',
      lastName: json['lastname']?.toString() ?? json['lastName']?.toString() ?? '',
      invoiceCount: asInt(json['invoices']) ?? totalScans,
      phone: json['phone']?.toString() ?? '',
      hasAccessToMobileApp:
          json['has_access_to_mobile_app'] == true ||
          json['has_access_to_mobile_app']?.toString() == '1',
      imageUrl: _imageUrl(json['image'] ?? json['image_url'] ?? json['imageUrl']),
      totalScans: totalScans,
      totalNet: (json['total_net'] ?? json['totalNet'] ?? 0).toDouble(),
      totalVat: (json['total_vat'] ?? json['totalVat'] ?? 0).toDouble(),
    );
  }
}

String? _imageUrl(dynamic value) {
  if (value == null) return null;
  final image = value.toString().trim();
  return image.isEmpty ? null : image;
}
