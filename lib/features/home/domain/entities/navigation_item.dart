class NavigationItem {
  final String id;
  final String title;
  final String icon;
  final String route;
  
  const NavigationItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.route,
  });
  
  NavigationItem copyWith({
    String? id,
    String? title,
    String? icon,
    String? route,
  }) {
    return NavigationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      route: route ?? this.route,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NavigationItem &&
        other.id == id &&
        other.title == title &&
        other.icon == icon &&
        other.route == route;
  }
  
  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        icon.hashCode ^
        route.hashCode;
  }
}
