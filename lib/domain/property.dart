class Property {
  const Property({
    this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.type,
    required this.operation,
    required this.price,
    required this.district,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.bedrooms,
    required this.bathrooms,
    required this.parking,
    required this.builtArea,
    required this.totalArea,
    required this.ageYears,
    required this.publicationStatus,
    required this.commercialStatus,
    required this.isDemo,
    this.imagePath,
    this.rejectionReason,
    this.cloudId,
  });

  final int? id;
  final int ownerId;
  final String title;
  final String description;
  final String type;
  final String operation;
  final double price;
  final String district;
  final String address;
  final double latitude;
  final double longitude;
  final int bedrooms;
  final int bathrooms;
  final int parking;
  final double builtArea;
  final double totalArea;
  final int ageYears;
  final String publicationStatus;
  final String commercialStatus;
  final bool isDemo;
  final String? imagePath;
  final String? rejectionReason;
  final String? cloudId;

  factory Property.fromMap(Map<String, Object?> map) => Property(
    id: map['id'] as int?,
    ownerId: map['owner_id'] as int,
    title: map['title'] as String,
    description: map['description'] as String,
    type: map['property_type'] as String,
    operation: map['operation'] as String,
    price: (map['price'] as num).toDouble(),
    district: map['district'] as String,
    address: map['address'] as String,
    latitude: (map['latitude'] as num).toDouble(),
    longitude: (map['longitude'] as num).toDouble(),
    bedrooms: map['bedrooms'] as int,
    bathrooms: map['bathrooms'] as int,
    parking: map['parking'] as int,
    builtArea: (map['built_area'] as num).toDouble(),
    totalArea: (map['total_area'] as num).toDouble(),
    ageYears: map['age_years'] as int,
    publicationStatus: map['publication_status'] as String,
    commercialStatus: map['commercial_status'] as String,
    isDemo: map['is_demo'] == 1 || map['is_demo'] == true,
    imagePath: map['image_path'] as String?,
    rejectionReason: map['rejection_reason'] as String?,
    cloudId: map['cloud_id'] as String?,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'owner_id': ownerId,
    'title': title,
    'description': description,
    'property_type': type,
    'operation': operation,
    'price': price,
    'currency': 'PEN',
    'department': 'Lima',
    'province': 'Lima',
    'district': district,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
    'parking': parking,
    'built_area': builtArea,
    'total_area': totalArea,
    'age_years': ageYears,
    'publication_status': publicationStatus,
    'commercial_status': commercialStatus,
    'is_demo': isDemo ? 1 : 0,
    'created_at': DateTime.now().toIso8601String(),
    'updated_at': DateTime.now().toIso8601String(),
  };
}
