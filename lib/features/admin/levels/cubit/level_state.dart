part of 'level_cubit.dart';

enum LevelViewStatus { initial, loading, loaded, saving, error }

class LevelState extends Equatable {
  const LevelState({
    this.status = LevelViewStatus.initial,
    this.levels = const [],
    this.selectedLevel,
    this.errorMessage,
  });

  final LevelViewStatus status;
  final List<LevelTemplate> levels;
  final LevelTemplate? selectedLevel;
  final String? errorMessage;

  LevelState copyWith({
    LevelViewStatus? status,
    List<LevelTemplate>? levels,
    LevelTemplate? selectedLevel,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LevelState(
      status: status ?? this.status,
      levels: levels ?? this.levels,
      selectedLevel: selectedLevel ?? this.selectedLevel,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, levels, selectedLevel, errorMessage];
}
