import 'package:equatable/equatable.dart';

import '../../../shared/models/profile.dart';
import '../../../shared/models/wave_enrollment.dart';
import '../../../shared/models/wave_lesson.dart';

enum HomeStatus { initial, loading, loaded, error, noEnrollment }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.profile,
    this.enrollment,
    this.levelLessons = const [],
    this.dailyTasks = const [],
    this.errorMessage,
  });

  final HomeStatus status;
  final Profile? profile;
  final WaveEnrollment? enrollment;
  final List<WaveLesson> levelLessons;
  final List<WaveLesson> dailyTasks;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    Profile? profile,
    WaveEnrollment? enrollment,
    List<WaveLesson>? levelLessons,
    List<WaveLesson>? dailyTasks,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      enrollment: enrollment ?? this.enrollment,
      levelLessons: levelLessons ?? this.levelLessons,
      dailyTasks: dailyTasks ?? this.dailyTasks,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        profile,
        enrollment,
        levelLessons,
        dailyTasks,
        errorMessage,
      ];
}
