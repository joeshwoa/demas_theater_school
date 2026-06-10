import 'package:equatable/equatable.dart';

import 'enums.dart';

class Profile extends Equatable {
  const Profile({
    required this.id,
    required this.email,
    this.fullName,
    this.avatarUrl,
    required this.qrToken,
    this.locale = 'ar',
    this.age,
    this.address,
    this.phone,
    this.gender,
    this.role = UserRole.student,
    this.profileCompleted = false,
  });

  final String id;
  final String email;
  final String? fullName;
  final String? avatarUrl;
  final String qrToken;
  final String locale;
  final int? age;
  final String? address;
  final String? phone;
  final Gender? gender;
  final UserRole role;
  final bool profileCompleted;

  bool get isAdmin => role == UserRole.admin;
  bool get isStudent => role == UserRole.student;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      qrToken: json['qr_token'] as String,
      locale: json['locale'] as String? ?? 'ar',
      age: json['age'] as int?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      gender: Gender.fromString(json['gender'] as String?),
      role: UserRole.fromString(json['role'] as String?),
      profileCompleted: json['profile_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'avatar_url': avatarUrl,
        'qr_token': qrToken,
        'locale': locale,
        'age': age,
        'address': address,
        'phone': phone,
        'gender': gender?.value,
        'role': role.value,
        'profile_completed': profileCompleted,
      };

  Profile copyWith({
    String? fullName,
    String? avatarUrl,
    String? locale,
    int? age,
    String? address,
    String? phone,
    Gender? gender,
    UserRole? role,
    bool? profileCompleted,
  }) {
    return Profile(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      qrToken: qrToken,
      locale: locale ?? this.locale,
      age: age ?? this.age,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      role: role ?? this.role,
      profileCompleted: profileCompleted ?? this.profileCompleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        avatarUrl,
        qrToken,
        locale,
        age,
        address,
        phone,
        gender,
        role,
        profileCompleted,
      ];
}
