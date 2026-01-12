class Destination {
  final String id;
  final String name;
  final String location;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  
  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
  });
  
  Destination copyWith({
    String? id,
    String? name,
    String? location,
    String? imageUrl,
    double? rating,
    int? reviewCount,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Destination &&
        other.id == id &&
        other.name == name &&
        other.location == location &&
        other.imageUrl == imageUrl &&
        other.rating == rating &&
        other.reviewCount == reviewCount;
  }
  
  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        location.hashCode ^
        imageUrl.hashCode ^
        rating.hashCode ^
        reviewCount.hashCode;
  }
}
