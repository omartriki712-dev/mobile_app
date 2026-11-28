import '../../../../schema/serializer_utils.dart';

class Supplier {
  final int? id;
  final String name;
  final String? slug;
  double? totalAmount;
  double? vat;
  double? netAmount;

  Supplier({
    this.id,
    required this.name,
    this.slug,
    this.totalAmount,
    this.vat,
    this.netAmount,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: asInt(json['id']),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString(),
      totalAmount:
          asDouble(jsonValue(json, 'total_amount', 'totalAmount')) ?? 0,
      vat: asDouble(json['vat']) ?? 0,
      netAmount: asDouble(jsonValue(json, 'net_amount', 'netAmount')) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'total_amount': totalAmount,
      'vat': vat,
      'net_amount': netAmount,
    };
  }

  Supplier copyWith({int? id, String? name, String? slug}) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      totalAmount: totalAmount,
      vat: vat,
      netAmount: netAmount,
    );
  }

  @override
  String toString() => 'Supplier(id: $id, name: $name)';
}
