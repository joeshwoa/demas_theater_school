import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/cubit/auth_cubit.dart';
import '../../shared/repositories/announcement_repository.dart';
import '../../shared/repositories/attendance_repository.dart';
import '../../shared/repositories/auth_repository.dart';
import '../../shared/repositories/score_repository.dart';
import '../../features/admin/grades/cubit/lesson_grading_cubit.dart';
import '../../features/admin/grades/cubit/score_category_cubit.dart';
import '../../features/admin/lessons/cubit/lesson_editor_cubit.dart';
import '../../features/admin/levels/cubit/level_cubit.dart';
import '../../features/admin/waves/cubit/wave_cubit.dart';
import '../../shared/repositories/invitation_repository.dart';
import '../../shared/repositories/level_repository.dart';
import '../../shared/repositories/lesson_repository.dart';
import '../../shared/repositories/profile_repository.dart';
import '../../shared/repositories/quiz_repository.dart';
import '../../shared/repositories/report_repository.dart';
import '../../shared/repositories/storage_repository.dart';
import '../../shared/repositories/wave_repository.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<SupabaseClient>()) return;

  final client = Supabase.instance.client;

  getIt.registerLazySingleton<SupabaseClient>(() => client);

  getIt.registerLazySingleton<AuthRepository>(() => AuthRepository(client));
  getIt.registerLazySingleton<ProfileRepository>(() => ProfileRepository(client));
  getIt.registerLazySingleton<InvitationRepository>(() => InvitationRepository(client));
  getIt.registerLazySingleton<LevelRepository>(() => LevelRepository(client));
  getIt.registerLazySingleton<LessonRepository>(() => LessonRepository(client));
  getIt.registerLazySingleton<WaveRepository>(() => WaveRepository(client));
  getIt.registerLazySingleton<AttendanceRepository>(() => AttendanceRepository(client));
  getIt.registerLazySingleton<ScoreRepository>(() => ScoreRepository(client));
  getIt.registerLazySingleton<AnnouncementRepository>(() => AnnouncementRepository(client));
  getIt.registerLazySingleton<QuizRepository>(() => QuizRepository(client));
  getIt.registerLazySingleton<ReportRepository>(() => ReportRepository(client));
  getIt.registerLazySingleton<StorageRepository>(() => StorageRepository(client));

  getIt.registerFactory<AuthCubit>(
    () => AuthCubit(
      authRepository: getIt<AuthRepository>(),
      profileRepository: getIt<ProfileRepository>(),
      invitationRepository: getIt<InvitationRepository>(),
    ),
  );

  getIt.registerFactory<LessonEditorCubit>(
    () => LessonEditorCubit(
      lessonRepository: getIt<LessonRepository>(),
      levelRepository: getIt<LevelRepository>(),
      storageRepository: getIt<StorageRepository>(),
      scoreRepository: getIt<ScoreRepository>(),
    ),
  );

  getIt.registerFactory<ScoreCategoryCubit>(
    () => ScoreCategoryCubit(
      scoreRepository: getIt<ScoreRepository>(),
      waveRepository: getIt<WaveRepository>(),
    ),
  );

  getIt.registerFactory<LessonGradingCubit>(
    () => LessonGradingCubit(
      scoreRepository: getIt<ScoreRepository>(),
      waveRepository: getIt<WaveRepository>(),
      profileRepository: getIt<ProfileRepository>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  getIt.registerFactory<WaveCubit>(
    () => WaveCubit(
      waveRepository: getIt<WaveRepository>(),
      levelRepository: getIt<LevelRepository>(),
      lessonRepository: getIt<LessonRepository>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  getIt.registerFactory<LevelCubit>(
    () => LevelCubit(levelRepository: getIt<LevelRepository>()),
  );
}
