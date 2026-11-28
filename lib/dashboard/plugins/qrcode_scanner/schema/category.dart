import '../../../../schema/serializer_utils.dart';

class Category {
  final int? id;
  final String name;
  final String? slug;
  double? totalAmount;
  double? vat;
  double? netAmount;

  Category({
    this.id,
    required this.name,
    this.slug,
    this.totalAmount,
    this.vat,
    this.netAmount,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: asInt(json['id']),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString(),
      totalAmount: asDouble(jsonValue(json, 'total_amount', 'totalAmount')),
      vat: asDouble(json['vat']),
      netAmount: asDouble(jsonValue(json, 'net_amount', 'netAmount')),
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

  Category copyWith({int? id, String? name, String? slug}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      totalAmount: totalAmount,
      vat: vat,
      netAmount: netAmount,
    );
  }

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
