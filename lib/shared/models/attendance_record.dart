import 'package:equatable/equatable.dart';

import 'enums.dart';

class AttendanceRecord extends Equatable {
  const AttendanceRecord({
    required this.id,
    required this.waveLessonId,
    required this.userId,
    required this.scannedAt,
    this.scannedBy,
    required this.minutesLate,
    required this.status,
    required this.attendancePoints,
    required this.createdAt,
  });

  final String id;
  final String waveLessonId;
  final String userId;
  final DateTime scannedAt;
  final String? scannedBy;
  final int minutesLate;
  final AttendanceStatus status;
  final int attendancePoints;
  final DateTime createdAt;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String,
      waveLessonId: json['wave_lesson_id'] as String,
      userId: json['user_id'] as String,
      scannedAt: DateTime.parse(json['scanned_at'] as String),
      scannedBy: json['scanned_by'] as String?,
      minutesLate: json['minutes_late'] as int? ?? 0,
      status: AttendanceStatus.fromString(json['status'] as String?),
      attendancePoints: json['attendance_points'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'wave_lesson_id': waveLessonId,
        'user_id': userId,
        'scanned_at': scannedAt.toIso8601String(),
        'scanned_by': scannedBy,
        'minutes_late': minutesLate,
        'status': status.dbValue,
        'attendance_points': attendancePoints,
        'created_at': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        waveLessonId,
        userId,
        scannedAt,
        scannedBy,
        minutesLate,
        status,
        attendancePoints,
        createdAt,
      ];
}
