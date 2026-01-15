class Supplier {
  final int? id;
  final String name;
  double? totalAmount;
  double? vat;
  double? netAmount;

  Supplier({
    this.id,
    required this.name,
    this.totalAmount,
    this.vat,
    this.netAmount,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: int.tryParse(json['id']),
      name: json['name'] ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      vat: (json['vat'] as num?)?.toDouble(),
      netAmount: (json['netAmount'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'totalAmount': totalAmount,
      'vat': vat,
      'netAmount': netAmount,
    };
  }

  Supplier copyWith({int? id, String? name}) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      totalAmount: totalAmount,
      vat: vat,
      netAmount: netAmount,
    );
  }

  @override
  String toString() => 'Supplier(id: $id, name: $name)';
}
