class Promo {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String discount;
  final DateTime? expiryDate;
  
  const Promo({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.discount,
    this.expiryDate,
  });
  
  Promo copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? discount,
    DateTime? expiryDate,
  }) {
    return Promo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      discount: discount ?? this.discount,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Promo &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.imageUrl == imageUrl &&
        other.discount == discount &&
        other.expiryDate == expiryDate;
  }
  
  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        imageUrl.hashCode ^
        discount.hashCode ^
        expiryDate.hashCode;
  }
}
