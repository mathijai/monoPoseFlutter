class Pin {
  final String id;
  final String? title;
  final String? description;
  final String? link;
  final String? dominantColor;
  final String? altText;
  final String? boardId;
  final String? createdAt;
  final PinImages? images;

  Pin({
    required this.id,
    this.title,
    this.description,
    this.link,
    this.dominantColor,
    this.altText,
    this.boardId,
    this.createdAt,
    this.images,
  });

  String? get bestImageUrl =>
      images?.size1200x?.url ??
      images?.size600x?.url ??
      images?.size400x300?.url ??
      images?.size150x150?.url;

  String? get thumbnailUrl =>
      images?.size400x300?.url ?? images?.size150x150?.url;

  factory Pin.fromJson(Map<String, dynamic> json) {
    final media = json['media'] as Map<String, dynamic>?;
    final imagesJson = media?['images'] as Map<String, dynamic>?;
    return Pin(
      id: json['id'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      link: json['link'] as String?,
      dominantColor: json['dominant_color'] as String?,
      altText: json['alt_text'] as String?,
      boardId: json['board_id'] as String?,
      createdAt: json['created_at'] as String?,
      images: imagesJson != null ? PinImages.fromJson(imagesJson) : null,
    );
  }
}

class PinImages {
  final PinImageSize? size150x150;
  final PinImageSize? size400x300;
  final PinImageSize? size600x;
  final PinImageSize? size1200x;

  PinImages({this.size150x150, this.size400x300, this.size600x, this.size1200x});

  factory PinImages.fromJson(Map<String, dynamic> json) {
    return PinImages(
      size150x150: json['150x150'] != null
          ? PinImageSize.fromJson(json['150x150'] as Map<String, dynamic>)
          : null,
      size400x300: json['400x300'] != null
          ? PinImageSize.fromJson(json['400x300'] as Map<String, dynamic>)
          : null,
      size600x: json['600x'] != null
          ? PinImageSize.fromJson(json['600x'] as Map<String, dynamic>)
          : null,
      size1200x: json['1200x'] != null
          ? PinImageSize.fromJson(json['1200x'] as Map<String, dynamic>)
          : null,
    );
  }
}

class PinImageSize {
  final String url;
  final int width;
  final int height;

  PinImageSize({required this.url, required this.width, required this.height});

  factory PinImageSize.fromJson(Map<String, dynamic> json) {
    return PinImageSize(
      url: json['url'] as String,
      width: json['width'] as int,
      height: json['height'] as int,
    );
  }
}
