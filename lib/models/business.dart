/// Represents a business entity with all its properties.
class Business {
  final String id;
  final String name;
  final String? category;
  final String? subCategory;
  final String? province;
  final String? district;
  final String? municipality;
  final int? ward;
  final String? tole;
  final String? address;
  final String? fullAddress;
  final String? phone;
  final String? altPhone;
  final String? email;
  final String? website;
  final String? description;
  final String? tags;
  final String? photoPath;
  final String? password;
  final String? createdAt;
  final String? updatedAt;
  final int status;
  final String? membershipAt;
  final String? expiryAt;

  bool get isActive => status == 1;

  /// Returns a formatted address string.
  String get formattedAddress {
    final parts = [
      tole,
      municipality,
      district,
      province,
    ].where((e) => e != null && e.isNotEmpty);

    return parts.join(', ');
  }

  /// Returns a list of tags.
  List<String> get tagList {
    if (tags == null || tags!.isEmpty) return [];
    return tags!
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
  }

  const Business({
    required this.id,
    required this.name,
    this.category,
    this.subCategory,
    this.province,
    this.district,
    this.municipality,
    this.ward,
    this.tole,
    this.address,
    this.fullAddress,
    this.phone,
    this.altPhone,
    this.email,
    this.website,
    this.description,
    this.tags,
    this.photoPath,
    this.password,
    this.createdAt,
    this.updatedAt,
    this.status = 1,
    this.membershipAt,
    this.expiryAt,
  });

  factory Business.fromMap(Map<String, dynamic> map) {
    return Business(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Unknown',
      category: map['category'] as String?,
      subCategory:
          map['sub_category'] as String? ?? map['subCategory'] as String?,
      province: map['province'] as String?,
      district: map['district'] as String?,
      municipality: map['municipality'] as String?,
      ward: map['ward'] as int?,
      tole: map['tole'] as String? ?? map['address'] as String?,
      address: map['address'] as String?,
      fullAddress:
          map['full_address'] as String? ?? map['fullAddress'] as String?,
      phone: map['phone'] as String?,
      altPhone: map['alt_phone'] as String? ?? map['altPhone'] as String?,
      email: map['email'] as String?,
      website: map['website'] as String?,
      description: map['description'] as String?,
      tags: map['tags'] as String?,
      photoPath: map['photo_path'] as String? ?? map['photoPath'] as String?,
      password: map['password'] as String?,
      createdAt: map['created_at'] as String? ?? map['createdAt'] as String?,
      updatedAt: map['updated_at'] as String? ?? map['updatedAt'] as String?,
      status: map['status'] as int? ?? 1,
      membershipAt:
          map['membership_at'] as String? ?? map['membershipAt'] as String?,
      expiryAt: map['expiry_at'] as String? ?? map['expiryAt'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'sub_category': subCategory,
      'province': province,
      'district': district,
      'municipality': municipality,
      'ward': ward,
      'tole': tole,
      'address': address,
      'full_address': fullAddress,
      'phone': phone,
      'alt_phone': altPhone,
      'email': email,
      'website': website,
      'description': description,
      'tags': tags,
      'photo_path': photoPath,
      'password': password,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'status': status,
      'membership_at': membershipAt,
      'expiry_at': expiryAt,
    };
  }

  Business copyWith({
    String? id,
    String? name,
    String? category,
    String? subCategory,
    String? province,
    String? district,
    String? municipality,
    int? ward,
    String? tole,
    String? address,
    String? fullAddress,
    String? phone,
    String? altPhone,
    String? email,
    String? website,
    String? description,
    String? tags,
    String? photoPath,
    String? password,
    String? createdAt,
    String? updatedAt,
    int? status,
    String? membershipAt,
    String? expiryAt,
  }) {
    return Business(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      province: province ?? this.province,
      district: district ?? this.district,
      municipality: municipality ?? this.municipality,
      ward: ward ?? this.ward,
      tole: tole ?? this.tole,
      address: address ?? this.address,
      fullAddress: fullAddress ?? this.fullAddress,
      phone: phone ?? this.phone,
      altPhone: altPhone ?? this.altPhone,
      email: email ?? this.email,
      website: website ?? this.website,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      photoPath: photoPath ?? this.photoPath,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      membershipAt: membershipAt ?? this.membershipAt,
      expiryAt: expiryAt ?? this.expiryAt,
    );
  }

  @override
  String toString() => 'Business(id: $id, name: $name, category: $category)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Business && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
