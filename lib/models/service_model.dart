class ServiceModel {
  final String id;
  final String title;
  final String description;
  final String icon;

  ServiceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  Map<String, dynamic> toMap() {
    return {'title': title, 'description': description, 'icon': icon};
  }

  factory ServiceModel.fromMap(String id, Map<String, dynamic> map) {
    return ServiceModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      icon: map['icon'] ?? 'hotel',
    );
  }
}
