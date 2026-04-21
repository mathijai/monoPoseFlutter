class Board {
  final String id;
  final String name;
  final String? description;
  final int? pinCount;
  final String? privacy;
  final String? imageCoverUrl;
  final List<String>? pinThumbnailUrls;

  Board({
    required this.id,
    required this.name,
    this.description,
    this.pinCount,
    this.privacy,
    this.imageCoverUrl,
    this.pinThumbnailUrls,
  });

  factory Board.fromJson(Map<String, dynamic> json) {
    final media = json['media'] as Map<String, dynamic>?;
    return Board(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      pinCount: json['pin_count'] as int?,
      privacy: json['privacy'] as String?,
      imageCoverUrl: media?['image_cover_url'] as String?,
      pinThumbnailUrls: (media?['pin_thumbnail_urls'] as List?)
          ?.map((e) => e as String)
          .toList(),
    );
  }
}
