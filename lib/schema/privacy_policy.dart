class PrivacyPolicy {
  final int id;
  final String title;
  final List<Block> blocks;

  PrivacyPolicy({
    required this.id,
    required this.title,
    required this.blocks,
  });

  factory PrivacyPolicy.fromJson(Map<String, dynamic> json) {
    return PrivacyPolicy(
      id: json['id'],
      title: json['title'],
      blocks: (json['blocks'] as List)
          .map((block) => Block.fromJson(block))
          .toList(),
    );
  }
}

class Block {
  final String? blockName;
  final String innerHTML;

  Block({
    this.blockName,
    required this.innerHTML,
  });

  factory Block.fromJson(Map<String, dynamic> json) {
    return Block(
      blockName: json['blockName'],
      innerHTML: json['innerHTML'],
    );
  }
}
