class LeaderboardUser {
  final String firstname;
  final String lastname;
  final String? imageUrl;
  final int totalScans;
  final double totalNet;
  final double totalVat;

  LeaderboardUser({
    required this.firstname,
    required this.lastname,
    this.imageUrl,
    required this.totalScans,
    required this.totalNet,
    required this.totalVat,
  });

  factory LeaderboardUser.fromJson(Map<String, dynamic> json) {
    return LeaderboardUser(
      firstname: json['firstname'] ?? '',
      lastname: json['lastname'] ?? '',
      imageUrl: json['image_url'],
      totalScans: json['total_scans'] ?? 0,
      totalNet: (json['total_net'] ?? 0).toDouble(),
      totalVat: (json['total_vat'] ?? 0).toDouble(),
    );
  }
}
