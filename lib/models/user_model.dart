class UserModel {
  final int id;
  final String mobileNumber;
  final String name;
  final String role;
  final String preferredLanguage;
  final String? profileImage;

  const UserModel({
    required this.id,
    required this.mobileNumber,
    required this.name,
    required this.role,
    required this.preferredLanguage,
    this.profileImage,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      mobileNumber: json['mobile_number'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? 'user',
      preferredLanguage: json['preferred_language'] ?? 'gu',
      profileImage: json['profile_image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'name': name,
      'role': role,
      'preferred_language': preferredLanguage,
      'profile_image': profileImage,
    };
  }

  bool get isAdmin => role == 'admin';
}
