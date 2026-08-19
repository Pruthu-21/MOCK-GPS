class SavedLocation {
  final int? id;
  final String name;
  final double latitude;
  final double longitude;
  final String? address;
  final String? icon;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  SavedLocation({
    this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address,
    this.icon,
    this.favorite = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'icon': icon,
      'favorite': favorite ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SavedLocation.fromMap(Map<String, dynamic> map) {
    return SavedLocation(
      id: map['id'],
      name: map['name'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      address: map['address'],
      icon: map['icon'],
      favorite: map['favorite'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  SavedLocation copyWith({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    String? address,
    String? icon,
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavedLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      icon: icon ?? this.icon,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
