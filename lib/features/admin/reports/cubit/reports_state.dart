part of 'reports_cubit.dart';

enum ReportsStatus { initial, loading, loaded, error }

class ReportFilters extends Equatable {
  const ReportFilters({
    this.waveId,
    this.levelId,
    this.lessonId,
    this.userId,
    this.categoryId,
    this.startDate,
    this.endDate,
  });

  final String? waveId;
  final String? levelId;
  final String? lessonId;
  final String? userId;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;

  ReportFilters copyWith({
    String? waveId,
    String? levelId,
    String? lessonId,
    String? userId,
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return ReportFilters(
      waveId: waveId ?? this.waveId,
      levelId: levelId ?? this.levelId,
      lessonId: lessonId ?? this.lessonId,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  List<Object?> get props =>
      [waveId, levelId, lessonId, userId, categoryId, startDate, endDate];
}

class ReportsState extends Equatable {
  const ReportsState({
    this.status = ReportsStatus.initial,
    this.filters = const ReportFilters(),
    this.waves = const [],
    this.levels = const [],
    this.profiles = const [],
    this.categories = const [],
    this.rankings = const [],
    this.attendance = const [],
    this.lessonScores = const [],
    this.waveStats = const {},
    this.errorMessage,
  });

  final ReportsStatus status;
  final ReportFilters filters;
  final List<Wave> waves;
  final List<LevelTemplate> levels;
  final List<Profile> profiles;
  final List<ScoreCategory> categories;
  final List<WaveUserRanking> rankings;
  final List<AttendanceRecord> attendance;
  final List<UserLessonScore> lessonScores;
  final Map<String, dynamic> waveStats;
  final String? errorMessage;

  ReportsState copyWith({
    ReportsStatus? status,
    ReportFilters? filters,
    List<Wave>? waves,
    List<LevelTemplate>? levels,
    List<Profile>? profiles,
    List<ScoreCategory>? categories,
    List<WaveUserRanking>? rankings,
    List<AttendanceRecord>? attendance,
    List<UserLessonScore>? lessonScores,
    Map<String, dynamic>? waveStats,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReportsState(
      status: status ?? this.status,
      filters: filters ?? this.filters,
      waves: waves ?? this.waves,
      levels: levels ?? this.levels,
      profiles: profiles ?? this.profiles,
      categories: categories ?? this.categories,
      rankings: rankings ?? this.rankings,
      attendance: attendance ?? this.attendance,
      lessonScores: lessonScores ?? this.lessonScores,
      waveStats: waveStats ?? this.waveStats,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        filters,
        waves,
        levels,
        profiles,
        categories,
        rankings,
        attendance,
        lessonScores,
        waveStats,
        errorMessage,
      ];
}
