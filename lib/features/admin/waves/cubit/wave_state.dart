part of 'wave_cubit.dart';

enum WaveStatusView { initial, loading, loaded, saving, error }

class WaveState extends Equatable {
  const WaveState({
    this.status = WaveStatusView.initial,
    this.waves = const [],
    this.selectedWave,
    this.waveLessons = const [],
    this.lessonTemplates = const [],
    this.errorMessage,
  });

  final WaveStatusView status;
  final List<Wave> waves;
  final Wave? selectedWave;
  final List<WaveLesson> waveLessons;
  final List<LessonTemplate> lessonTemplates;
  final String? errorMessage;

  WaveState copyWith({
    WaveStatusView? status,
    List<Wave>? waves,
    Wave? selectedWave,
    List<WaveLesson>? waveLessons,
    List<LessonTemplate>? lessonTemplates,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WaveState(
      status: status ?? this.status,
      waves: waves ?? this.waves,
      selectedWave: selectedWave ?? this.selectedWave,
      waveLessons: waveLessons ?? this.waveLessons,
      lessonTemplates: lessonTemplates ?? this.lessonTemplates,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, waves, selectedWave, waveLessons, lessonTemplates, errorMessage];
}
