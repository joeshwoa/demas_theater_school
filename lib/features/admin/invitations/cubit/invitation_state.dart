part of 'invitation_cubit.dart';

enum InvitationStatus { initial, loading, loaded, saving, error }

class InvitationState extends Equatable {
  const InvitationState({
    this.status = InvitationStatus.initial,
    this.codes = const [],
    this.lastCreatedCode,
    this.errorMessage,
  });

  final InvitationStatus status;
  final List<InvitationCode> codes;
  final InvitationCode? lastCreatedCode;
  final String? errorMessage;

  InvitationState copyWith({
    InvitationStatus? status,
    List<InvitationCode>? codes,
    InvitationCode? lastCreatedCode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InvitationState(
      status: status ?? this.status,
      codes: codes ?? this.codes,
      lastCreatedCode: lastCreatedCode ?? this.lastCreatedCode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, codes, lastCreatedCode, errorMessage];
}
