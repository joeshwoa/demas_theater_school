part of 'attendance_scan_cubit.dart';

enum AttendanceScanStatus { initial, loading, loaded, scanning, result, error }

class AttendanceScanResult {
  const AttendanceScanResult({
    required this.success,
    this.status,
    this.attendancePoints,
    this.minutesLate,
    this.userId,
    this.error,
    this.profile,
  });

  final bool success;
  final AttendanceStatus? status;
  final int? attendancePoints;
  final int? minutesLate;
  final String? userId;
  final String? error;
  final Profile? profile;
}

class AttendanceScanState extends Equatable {
  const AttendanceScanState({
    this.status = AttendanceScanStatus.initial,
    this.waves = const [],
    this.waveLessons = const [],
    this.lessonTemplates = const [],
    this.selectedWaveId,
    this.selectedWaveLessonId,
    this.recentRecords = const [],
    this.scanResult,
    this.errorMessage,
  });

  final AttendanceScanStatus status;
  final List<Wave> waves;
  final List<WaveLesson> waveLessons;
  final List<LessonTemplate> lessonTemplates;
  final String? selectedWaveId;
  final String? selectedWaveLessonId;
  final List<AttendanceRecord> recentRecords;
  final AttendanceScanResult? scanResult;
  final String? errorMessage;

  WaveLesson? get selectedWaveLesson {
    if (selectedWaveLessonId == null) return null;
    return waveLessons.cast<WaveLesson?>().firstWhere(
          (wl) => wl?.id == selectedWaveLessonId,
          orElse: () => null,
        );
  }

  AttendanceScanState copyWith({
    AttendanceScanStatus? status,
    List<Wave>? waves,
    List<WaveLesson>? waveLessons,
    List<LessonTemplate>? lessonTemplates,
    String? selectedWaveId,
    String? selectedWaveLessonId,
    List<AttendanceRecord>? recentRecords,
    AttendanceScanResult? scanResult,
    String? errorMessage,
    bool clearResult = false,
    bool clearError = false,
  }) {
    return AttendanceScanState(
      status: status ?? this.status,
      waves: waves ?? this.waves,
      waveLessons: waveLessons ?? this.waveLessons,
      lessonTemplates: lessonTemplates ?? this.lessonTemplates,
      selectedWaveId: selectedWaveId ?? this.selectedWaveId,
      selectedWaveLessonId:
          selectedWaveLessonId ?? this.selectedWaveLessonId,
      recentRecords: recentRecords ?? this.recentRecords,
      scanResult: clearResult ? null : (scanResult ?? this.scanResult),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        waves,
        waveLessons,
        lessonTemplates,
        selectedWaveId,
        selectedWaveLessonId,
        recentRecords,
        scanResult,
        errorMessage,
      ];
}
