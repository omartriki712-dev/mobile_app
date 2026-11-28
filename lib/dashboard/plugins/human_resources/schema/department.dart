import '../../../../schema/serializer_utils.dart';

class Department {
  const Department({required this.id, required this.name});

  final int id;
  final String name;

  factory Department.fromJson(Map<String, dynamic> json) {
    final id = asInt(json['id']);
    if (id == null) {
      throw const FormatException('Department is missing an ID.');
    }
    return Department(id: id, name: json['name']?.toString() ?? '');
  }
}
