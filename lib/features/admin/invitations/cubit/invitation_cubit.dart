import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../shared/models/invitation_code.dart';
import '../../../../shared/repositories/invitation_repository.dart';

part 'invitation_state.dart';

class InvitationCubit extends Cubit<InvitationState> {
  InvitationCubit({required InvitationRepository invitationRepository})
      : _invitationRepository = invitationRepository,
        super(const InvitationState());

  final InvitationRepository _invitationRepository;
  final _uuid = const Uuid();

  Future<void> loadCodes() async {
    emit(state.copyWith(status: InvitationStatus.loading, clearError: true));
    try {
      final codes = await _invitationRepository.getAll();
      emit(state.copyWith(status: InvitationStatus.loaded, codes: codes));
    } catch (e) {
      emit(state.copyWith(
        status: InvitationStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> generateCode({
    int maxUses = 1,
    DateTime? expiresAt,
  }) async {
    emit(state.copyWith(status: InvitationStatus.saving, clearError: true));
    try {
      final code = _uuid.v4().substring(0, 8).toUpperCase();
      final created = await _invitationRepository.create(
        code: code,
        maxUses: maxUses,
        expiresAt: expiresAt,
      );
      await loadCodes();
      emit(state.copyWith(lastCreatedCode: created));
      return true;
    } catch (e) {
      emit(state.copyWith(
        status: InvitationStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<void> deactivateCode(String id) async {
    emit(state.copyWith(status: InvitationStatus.saving, clearError: true));
    try {
      await _invitationRepository.deactivate(id);
      await loadCodes();
    } catch (e) {
      emit(state.copyWith(
        status: InvitationStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
