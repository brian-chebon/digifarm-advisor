class UserModel {
  final String id;
  final String firebaseUid;
  final String name;
  final String phone;
  final String village;
  final String county;
  final List<String> crops;
  final String kycStatus;
  final String? photoUrl;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.firebaseUid,
    required this.name,
    required this.phone,
    required this.village,
    required this.county,
    required this.crops,
    required this.kycStatus,
    this.photoUrl,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      firebaseUid: json['firebase_uid'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      village: json['village'] as String? ?? '',
      county: json['county'] as String? ?? '',
      crops: List<String>.from(json['crops'] ?? []),
      kycStatus: json['kyc_status'] as String? ?? 'none',
      photoUrl: json['photo_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firebase_uid': firebaseUid,
      'name': name,
      'phone': phone,
      'village': village,
      'county': county,
      'crops': crops,
      'kyc_status': kycStatus,
      'photo_url': photoUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? name,
    String? village,
    String? county,
    List<String>? crops,
    String? kycStatus,
    String? photoUrl,
  }) {
    return UserModel(
      id: id,
      firebaseUid: firebaseUid,
      name: name ?? this.name,
      phone: phone,
      village: village ?? this.village,
      county: county ?? this.county,
      crops: crops ?? this.crops,
      kycStatus: kycStatus ?? this.kycStatus,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
    );
  }
}
