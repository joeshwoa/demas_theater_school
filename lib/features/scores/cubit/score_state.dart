import 'package:equatable/equatable.dart';

import '../../../shared/models/user_category_total.dart';

enum ScoreStatus { initial, loading, loaded, error }

class WaveScoreGroup extends Equatable {
  const WaveScoreGroup({
    required this.waveId,
    required this.waveName,
    required this.categories,
    this.lessonBreakdown = const [],
  });

  final String waveId;
  final String waveName;
  final List<UserCategoryTotal> categories;
  final List<UserLessonScoreBreakdown> lessonBreakdown;

  double get overallTotal =>
      categories.fold(0.0, (sum, c) => sum + c.totalScore);

  @override
  List<Object?> get props => [waveId, waveName, categories, lessonBreakdown];
}

class ScoreState extends Equatable {
  const ScoreState({
    this.status = ScoreStatus.initial,
    this.waveGroups = const [],
    this.errorMessage,
  });

  final ScoreStatus status;
  final List<WaveScoreGroup> waveGroups;
  final String? errorMessage;

  ScoreState copyWith({
    ScoreStatus? status,
    List<WaveScoreGroup>? waveGroups,
    String? errorMessage,
  }) {
    return ScoreState(
      status: status ?? this.status,
      waveGroups: waveGroups ?? this.waveGroups,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, waveGroups, errorMessage];
}
