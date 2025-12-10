class Supplier {
  final int? id;
  final String name;

  Supplier({
    this.id,
    required this.name,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'],
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  Supplier copyWith({
    int? id,
    String? name,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  String toString() => 'Supplier(id: $id, name: $name)';
}
