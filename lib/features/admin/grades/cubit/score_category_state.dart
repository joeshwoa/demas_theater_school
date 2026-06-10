part of 'score_category_cubit.dart';

enum ScoreCategoryStatus { initial, loading, loaded, saving, error }

class ScoreCategoryState extends Equatable {
  const ScoreCategoryState({
    this.status = ScoreCategoryStatus.initial,
    this.waves = const [],
    this.globalCategories = const [],
    this.waveOverrides = const [],
    this.effectiveCategories = const [],
    this.selectedWaveId,
    this.errorMessage,
  });

  final ScoreCategoryStatus status;
  final List<Wave> waves;
  final List<ScoreCategory> globalCategories;
  final List<ScoreCategory> waveOverrides;
  final List<ScoreCategory> effectiveCategories;
  final String? selectedWaveId;
  final String? errorMessage;

  List<ScoreCategory> get skillGlobals =>
      globalCategories.where((c) => !c.isAttendance).toList();

  ScoreCategoryState copyWith({
    ScoreCategoryStatus? status,
    List<Wave>? waves,
    List<ScoreCategory>? globalCategories,
    List<ScoreCategory>? waveOverrides,
    List<ScoreCategory>? effectiveCategories,
    String? selectedWaveId,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ScoreCategoryState(
      status: status ?? this.status,
      waves: waves ?? this.waves,
      globalCategories: globalCategories ?? this.globalCategories,
      waveOverrides: waveOverrides ?? this.waveOverrides,
      effectiveCategories: effectiveCategories ?? this.effectiveCategories,
      selectedWaveId: selectedWaveId ?? this.selectedWaveId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        waves,
        globalCategories,
        waveOverrides,
        effectiveCategories,
        selectedWaveId,
        errorMessage,
      ];
}
