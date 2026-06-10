import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/admin/invitations/cubit/invitation_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminInvitationsScreen extends StatelessWidget {
  const AdminInvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InvitationCubit(invitationRepository: getIt())..loadCodes(),
      child: const _InvitationsView(),
    );
  }
}

class _InvitationsView extends StatelessWidget {
  const _InvitationsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.invitations)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-invitations',
        onPressed: () => context.read<InvitationCubit>().generateCode(),
        icon: const Icon(Icons.add),
        label: Text(l10n.createInvitation),
      ),
      body: BlocBuilder<InvitationCubit, InvitationState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == InvitationStatus.loading,
            error: state.errorMessage,
            isEmpty: state.codes.isEmpty,
            onRetry: () => context.read<InvitationCubit>().loadCodes(),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: state.codes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final code = state.codes[index];
                return ListTile(
                  tileColor: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: Text(code.code, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${code.usesCount}/${code.maxUses}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code.code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.success)),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
