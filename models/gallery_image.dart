class GalleryImage {
  final String id;
  final String? userId;
  final String? imageUrl;
  final String? caption;
  final DateTime? uploadedAt;

  GalleryImage({
    required this.id,
    this.userId,
    this.imageUrl,
    this.caption,
    this.uploadedAt,
  });

  factory GalleryImage.fromMap(Map<String, dynamic> map) {
    return GalleryImage(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      imageUrl: map['image_url'] as String?,
      caption: map['caption'] as String?,
      uploadedAt: map['uploaded_at'] != null
          ? DateTime.tryParse(map['uploaded_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'image_url': imageUrl,
      'caption': caption,
      'uploaded_at': uploadedAt?.toIso8601String(),
    };
  }
}
