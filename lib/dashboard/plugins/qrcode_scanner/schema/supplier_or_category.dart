import '../../../../schema/serializer_utils.dart';

class SupplierOrCategory {
  final int id;
  final String name;

  const SupplierOrCategory({required this.id, required this.name});

  factory SupplierOrCategory.fromJson(Map<String, dynamic> json) {
    final id = asInt(json['id']);
    if (id == null) {
      throw const FormatException(
        'Expected supplier/category id to be an integer.',
      );
    }
    return SupplierOrCategory(id: id, name: json['name']?.toString() ?? '');
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
