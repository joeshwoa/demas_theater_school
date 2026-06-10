import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/models/user_category_total.dart';
import '../../../shared/repositories/score_repository.dart';
import 'score_state.dart';

class ScoreCubit extends Cubit<ScoreState> {
  ScoreCubit({
    required ScoreRepository scoreRepository,
    SupabaseClient? supabaseClient,
  })  : _scoreRepository = scoreRepository,
        _client = supabaseClient ?? Supabase.instance.client,
        super(const ScoreState());

  final ScoreRepository _scoreRepository;
  final SupabaseClient _client;

  Future<void> load() async {
    emit(state.copyWith(status: ScoreStatus.loading, errorMessage: null));

    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        emit(state.copyWith(
          status: ScoreStatus.error,
          errorMessage: 'Not authenticated',
        ));
        return;
      }

      final totals = await _scoreRepository.getUserWaveCategoryTotals(
        userId: userId,
      );
      final byWave = <String, List<UserCategoryTotal>>{};
      final waveNames = <String, String>{};

      for (final row in totals) {
        byWave.putIfAbsent(row.waveId, () => []).add(row);
        if (row.waveName != null) waveNames[row.waveId] = row.waveName!;
      }

      final groups = <WaveScoreGroup>[];
      for (final entry in byWave.entries) {
        final breakdown = await _scoreRepository.getUserLessonBreakdown(
          userId: userId,
          waveId: entry.key,
        );
        entry.value.sort((a, b) {
          final aOrder = a.category?.sortOrder ?? 0;
          final bOrder = b.category?.sortOrder ?? 0;
          if (a.category?.isAttendance == true) return -1;
          if (b.category?.isAttendance == true) return 1;
          return aOrder.compareTo(bOrder);
        });
        groups.add(WaveScoreGroup(
          waveId: entry.key,
          waveName: waveNames[entry.key] ?? entry.key.substring(0, 8),
          categories: entry.value,
          lessonBreakdown: breakdown,
        ));
      }

      emit(state.copyWith(status: ScoreStatus.loaded, waveGroups: groups));
    } catch (e) {
      emit(state.copyWith(
        status: ScoreStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
