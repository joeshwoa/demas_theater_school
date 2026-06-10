part of 'lesson_editor_cubit.dart';

enum LessonEditorStatus { initial, loading, loaded, saving, error }

class LessonEditorState extends Equatable {
  const LessonEditorState({
    this.status = LessonEditorStatus.initial,
    this.lessons = const [],
    this.levels = const [],
    this.selectedLesson,
    this.materialBlocks = const [],
    this.skillCategories = const [],
    this.errorMessage,
  });

  final LessonEditorStatus status;
  final List<LessonTemplate> lessons;
  final List<LevelTemplate> levels;
  final LessonTemplate? selectedLesson;
  final List<MaterialBlock> materialBlocks;
  final List<ScoreCategory> skillCategories;
  final String? errorMessage;

  LessonEditorState copyWith({
    LessonEditorStatus? status,
    List<LessonTemplate>? lessons,
    List<LevelTemplate>? levels,
    LessonTemplate? selectedLesson,
    List<MaterialBlock>? materialBlocks,
    List<ScoreCategory>? skillCategories,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LessonEditorState(
      status: status ?? this.status,
      lessons: lessons ?? this.lessons,
      levels: levels ?? this.levels,
      selectedLesson: selectedLesson ?? this.selectedLesson,
      materialBlocks: materialBlocks ?? this.materialBlocks,
      skillCategories: skillCategories ?? this.skillCategories,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        lessons,
        levels,
        selectedLesson,
        materialBlocks,
        skillCategories,
        errorMessage,
      ];
}
