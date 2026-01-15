class Category {
  final int? id;
  final String name;
  double? totalAmount;
  double? vat;
  double? netAmount;

  Category({
    this.id,
    required this.name,
    this.totalAmount,
    this.vat,
    this.netAmount,
  });

  // Factory constructor to create an instance from JSON
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.tryParse(json['id'].toString()),
      name: json['name'] ?? '',
      totalAmount: json['totalAmount']?.toDouble(),
      vat: json['vat']?.toDouble(),
      netAmount: json['netAmount']?.toDouble(),
    );
  }

  // Convert instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'totalAmount': totalAmount,
      'vat': vat,
      'netAmount': netAmount,
    };
  }

  // Copy values while modifying specific fields
  Category copyWith({int? id, String? name}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      totalAmount: totalAmount,
      vat: vat,
      netAmount: netAmount,
    );
  }

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
