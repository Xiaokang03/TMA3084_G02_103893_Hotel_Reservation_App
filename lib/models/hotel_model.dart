class HotelModel {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const HotelModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory HotelModel.fromMap(String id, Map<String, dynamic> map) {
    return HotelModel(
      id: id,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
    );
  }
}
