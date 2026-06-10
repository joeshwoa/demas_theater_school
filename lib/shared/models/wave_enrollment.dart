import 'package:equatable/equatable.dart';

import 'level_template.dart';

class WaveEnrollment extends Equatable {
  const WaveEnrollment({
    required this.id,
    required this.waveId,
    required this.userId,
    this.currentLevelId,
    required this.enrolledAt,
    this.currentLevel,
    this.waveName,
  });

  final String id;
  final String waveId;
  final String userId;
  final String? currentLevelId;
  final DateTime enrolledAt;
  final LevelTemplate? currentLevel;
  final String? waveName;

  factory WaveEnrollment.fromJson(Map<String, dynamic> json) {
    return WaveEnrollment(
      id: json['id'] as String,
      waveId: json['wave_id'] as String,
      userId: json['user_id'] as String,
      currentLevelId: json['current_level_id'] as String?,
      enrolledAt: DateTime.parse(json['enrolled_at'] as String),
      currentLevel: json['level_templates'] != null
          ? LevelTemplate.fromJson(
              json['level_templates'] as Map<String, dynamic>,
            )
          : null,
      waveName: json['waves'] != null
          ? (json['waves'] as Map<String, dynamic>)['name'] as String?
          : null,
    );
  }

  @override
  List<Object?> get props =>
      [id, waveId, userId, currentLevelId, enrolledAt, currentLevel, waveName];
}
