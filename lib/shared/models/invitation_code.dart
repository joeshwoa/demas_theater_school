import 'package:equatable/equatable.dart';

class InvitationCode extends Equatable {
  const InvitationCode({
    required this.id,
    required this.code,
    this.createdBy,
    required this.maxUses,
    required this.usesCount,
    this.expiresAt,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String code;
  final String? createdBy;
  final int maxUses;
  final int usesCount;
  final DateTime? expiresAt;
  final bool isActive;
  final DateTime createdAt;

  bool get isValid {
    if (!isActive) return false;
    if (usesCount >= maxUses) return false;
    if (expiresAt != null && expiresAt!.isBefore(DateTime.now())) return false;
    return true;
  }

  factory InvitationCode.fromJson(Map<String, dynamic> json) {
    return InvitationCode(
      id: json['id'] as String,
      code: json['code'] as String,
      createdBy: json['created_by'] as String?,
      maxUses: json['max_uses'] as int,
      usesCount: json['uses_count'] as int,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'created_by': createdBy,
        'max_uses': maxUses,
        'uses_count': usesCount,
        'expires_at': expiresAt?.toIso8601String(),
        'is_active': isActive,
        'created_at': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props =>
      [id, code, createdBy, maxUses, usesCount, expiresAt, isActive, createdAt];
}
