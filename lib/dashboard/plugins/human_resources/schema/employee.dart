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
  });

  final int id;
  final String firstName;
  final String lastName;
  final int invoiceCount;
  final String phone;
  final bool hasAccessToMobileApp;
  final String? imageUrl;

  String get fullName => '$firstName $lastName'.trim();

  factory Employee.fromJson(Map<String, dynamic> json) {
    final id = asInt(json['id']);
    if (id == null) {
      throw const FormatException('Employee is missing an ID.');
    }
    return Employee(
      id: id,
      firstName: json['firstname']?.toString() ?? '',
      lastName: json['lastname']?.toString() ?? '',
      invoiceCount: asInt(json['invoices']) ?? 0,
      phone: json['phone']?.toString() ?? '',
      hasAccessToMobileApp:
          json['has_access_to_mobile_app'] == true ||
          json['has_access_to_mobile_app']?.toString() == '1',
      imageUrl: _imageUrl(json['image']),
    );
  }
}

String? _imageUrl(dynamic value) {
  if (value == null) return null;
  final image = value.toString().trim();
  return image.isEmpty ? null : image;
}
