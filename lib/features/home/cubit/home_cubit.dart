import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/repositories/profile_repository.dart';
import '../../../shared/repositories/wave_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required ProfileRepository profileRepository,
    required WaveRepository waveRepository,
    SupabaseClient? supabaseClient,
  })  : _profileRepository = profileRepository,
        _waveRepository = waveRepository,
        _client = supabaseClient ?? Supabase.instance.client,
        super(const HomeState());

  final ProfileRepository _profileRepository;
  final WaveRepository _waveRepository;
  final SupabaseClient _client;

  Future<void> load() async {
    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));

    try {
      final profile = await _profileRepository.getCurrentProfile();
      final userId = _client.auth.currentUser?.id;

      if (userId == null) {
        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: 'Not authenticated',
        ));
        return;
      }

      final enrollment = await _waveRepository.getActiveEnrollment(userId);
      if (enrollment == null || enrollment.currentLevelId == null) {
        emit(state.copyWith(
          status: HomeStatus.noEnrollment,
          profile: profile,
        ));
        return;
      }

      final levelLessons = await _waveRepository.getWaveLessonsForLevel(
        waveId: enrollment.waveId,
        levelId: enrollment.currentLevelId!,
      );

      var dailyTasks = await _waveRepository.getDailyTasks(
        waveId: enrollment.waveId,
      );

      if (dailyTasks.isEmpty) {
        dailyTasks = await _waveRepository.getUpcomingLessons(
          waveId: enrollment.waveId,
          limit: 5,
        );
      }

      emit(state.copyWith(
        status: HomeStatus.loaded,
        profile: profile,
        enrollment: enrollment,
        levelLessons: levelLessons,
        dailyTasks: dailyTasks,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
