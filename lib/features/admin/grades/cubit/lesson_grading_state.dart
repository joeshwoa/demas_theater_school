part of 'lesson_grading_cubit.dart';

enum LessonGradingStatus { initial, loading, loaded, saving, error }

class LessonGradingState extends Equatable {
  const LessonGradingState({
    this.status = LessonGradingStatus.initial,
    this.waves = const [],
    this.waveLessons = const [],
    this.profiles = const [],
    this.categories = const [],
    this.lessonScores = const [],
    this.selectedWaveId,
    this.selectedWaveLessonId,
    this.selectedUserId,
    this.errorMessage,
  });

  final LessonGradingStatus status;
  final List<Wave> waves;
  final List<WaveLesson> waveLessons;
  final List<Profile> profiles;
  final List<ScoreCategory> categories;
  final List<UserLessonScore> lessonScores;
  final String? selectedWaveId;
  final String? selectedWaveLessonId;
  final String? selectedUserId;
  final String? errorMessage;

  WaveLesson? get selectedWaveLesson {
    if (selectedWaveLessonId == null) return null;
    for (final wl in waveLessons) {
      if (wl.id == selectedWaveLessonId) return wl;
    }
    return null;
  }

  LessonGradingState copyWith({
    LessonGradingStatus? status,
    List<Wave>? waves,
    List<WaveLesson>? waveLessons,
    List<Profile>? profiles,
    List<ScoreCategory>? categories,
    List<UserLessonScore>? lessonScores,
    String? selectedWaveId,
    String? selectedWaveLessonId,
    String? selectedUserId,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LessonGradingState(
      status: status ?? this.status,
      waves: waves ?? this.waves,
      waveLessons: waveLessons ?? this.waveLessons,
      profiles: profiles ?? this.profiles,
      categories: categories ?? this.categories,
      lessonScores: lessonScores ?? this.lessonScores,
      selectedWaveId: selectedWaveId ?? this.selectedWaveId,
      selectedWaveLessonId:
          selectedWaveLessonId ?? this.selectedWaveLessonId,
      selectedUserId: selectedUserId ?? this.selectedUserId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        waves,
        waveLessons,
        profiles,
        categories,
        lessonScores,
        selectedWaveId,
        selectedWaveLessonId,
        selectedUserId,
        errorMessage,
      ];
}
