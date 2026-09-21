class PortfolioItem {
  final String id;
  final String owner;
  final String title;
  final String category;
  final String description;
  final String type; // "before-after" | "single" | "reel"
  final String? beforeImage;
  final String? afterImage;
  final String? singleImage;
  final String? videoUrl;
  final String? thumbnail;
  final bool isPublic;
  final DateTime? createdAt;

  PortfolioItem({
    required this.id,
    required this.owner,
    required this.title,
    required this.category,
    required this.description,
    required this.type,
    this.beforeImage,
    this.afterImage,
    this.singleImage,
    this.videoUrl,
    this.thumbnail,
    required this.isPublic,
    this.createdAt,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      owner: json['owner']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString() ?? 'single',
      beforeImage: json['beforeImage']?.toString(),
      afterImage: json['afterImage']?.toString(),
      singleImage: json['singleImage']?.toString() ?? json['imageUrl']?.toString(),
      videoUrl: json['videoUrl']?.toString(),
      thumbnail: json['thumbnail']?.toString(),
      isPublic: json['isPublic'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  // Media URL resolver
  String get displayMediaUrl {
    final raw = videoUrl ?? singleImage ?? beforeImage ?? afterImage ?? thumbnail ?? '';
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('/data/') || raw.startsWith('file://')) return raw;
    return 'https://beautyleap.onrender.com${raw.startsWith('/') ? raw : '/$raw'}';
  }

  String get displayBeforeUrl {
    final raw = beforeImage ?? '';
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('/data/') || raw.startsWith('file://')) return raw;
    return 'https://beautyleap.onrender.com${raw.startsWith('/') ? raw : '/$raw'}';
  }

  String get displayAfterUrl {
    final raw = afterImage ?? '';
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('/data/') || raw.startsWith('file://')) return raw;
    return 'https://beautyleap.onrender.com${raw.startsWith('/') ? raw : '/$raw'}';
  }
}
