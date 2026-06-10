import 'package:cached_network_image/cached_network_image.dart';
import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/admin/users/cubit/user_management_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/enums.dart';
import 'package:demas_school/shared/models/profile.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PendingUsersScreen extends StatelessWidget {
  const PendingUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserManagementCubit(
        profileRepository: getIt(),
        waveRepository: getIt(),
        levelRepository: getIt(),
      )..loadUsers(),
      child: const _PendingUsersView(),
    );
  }
}

class _PendingUsersView extends StatelessWidget {
  const _PendingUsersView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.pendingUsers)),
      body: BlocConsumer<UserManagementCubit, UserManagementState>(
        listener: (context, state) {
          if (state.lastEnrollSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.success)),
            );
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          final pending = state.profiles
              .where((p) => p.isStudent && !state.enrollmentByUserId.containsKey(p.id))
              .toList();

          return AsyncStateView(
            isLoading: state.status == UserManagementStatus.loading,
            error: state.status == UserManagementStatus.error
                ? state.errorMessage
                : null,
            isEmpty: pending.isEmpty,
            onRetry: () => context.read<UserManagementCubit>().loadUsers(),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: pending.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final profile = pending[index];
                return _PendingUserCard(
                  profile: profile,
                  state: state,
                  onAssign: () => _showAssignDialog(context, state, profile),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAssignDialog(
    BuildContext context,
    UserManagementState state,
    Profile profile,
  ) async {
    final cubit = context.read<UserManagementCubit>();
    await showDialog<void>(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: cubit,
        child: _AssignWaveDialog(
          userId: profile.id,
          userName: profile.fullName ?? profile.email,
        ),
      ),
    );
  }
}

class _PendingUserCard extends StatelessWidget {
  const _PendingUserCard({
    required this.profile,
    required this.state,
    required this.onAssign,
  });

  final Profile profile;
  final UserManagementState state;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.mint,
                  backgroundImage: profile.avatarUrl != null
                      ? CachedNetworkImageProvider(profile.avatarUrl!)
                      : null,
                  child: profile.avatarUrl == null
                      ? Text(
                          (profile.fullName?.isNotEmpty == true
                                  ? profile.fullName![0]
                                  : '?')
                              .toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName ?? profile.email,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        profile.email,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!profile.profileCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.profileIncomplete,
                  style: const TextStyle(color: AppColors.warning),
                ),
              )
            else ...[
              _InfoRow(label: l10n.age, value: '${profile.age ?? '—'}'),
              _InfoRow(label: l10n.phone, value: profile.phone ?? '—'),
              _InfoRow(label: l10n.address, value: profile.address ?? '—'),
              if (profile.gender != null)
                _InfoRow(
                  label: l10n.gender,
                  value: _genderLabel(l10n, profile.gender!),
                ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push('/admin/users/${profile.id}'),
                    child: Text(l10n.userDetails),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: state.waves.isEmpty ? null : onAssign,
                    icon: const Icon(Icons.assignment_ind, size: 18),
                    label: Text(l10n.assignWaveLevel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _genderLabel(AppLocalizations l10n, Gender gender) => switch (gender) {
        Gender.male => l10n.genderMale,
        Gender.female => l10n.genderFemale,
        Gender.other => l10n.genderOther,
        Gender.preferNotToSay => l10n.genderPreferNotToSay,
      };
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _AssignWaveDialog extends StatefulWidget {
  const _AssignWaveDialog({
    required this.userId,
    required this.userName,
  });

  final String userId;
  final String userName;

  @override
  State<_AssignWaveDialog> createState() => _AssignWaveDialogState();
}

class _AssignWaveDialogState extends State<_AssignWaveDialog> {
  String? _waveId;
  String? _levelId;
  bool _initialized = false;

  void _sync(UserManagementState state) {
    final existing = state.enrollmentByUserId[widget.userId];
    final waveIds = state.waves.map((w) => w.id).toSet();
    final levelIds = state.levels.map((l) => l.id).toSet();

    _waveId ??= existing?.waveId != null && waveIds.contains(existing!.waveId)
        ? existing.waveId
        : state.waves.isNotEmpty
            ? state.waves.first.id
            : null;

    _levelId ??= existing?.levelId != null && levelIds.contains(existing!.levelId)
        ? existing.levelId
        : state.levels.isNotEmpty
            ? state.levels.first.id
            : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<UserManagementCubit, UserManagementState>(
      listenWhen: (prev, next) => next.lastEnrollSuccess,
      listener: (context, state) => Navigator.pop(context),
      builder: (context, state) {
        if (!_initialized) {
          _sync(state);
          _initialized = true;
        }

        final isSaving = state.status == UserManagementStatus.saving;

        return AlertDialog(
          title: Text(l10n.assignWaveLevel),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.userName),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _waveId,
                  decoration: InputDecoration(labelText: l10n.wave),
                  items: state.waves
                      .map((w) => DropdownMenuItem(
                            value: w.id,
                            child: Text(w.name),
                          ))
                      .toList(),
                  onChanged: isSaving ? null : (v) => setState(() => _waveId = v),
                ),
                const SizedBox(height: 12),
                if (state.levels.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: _levelId,
                    decoration: InputDecoration(labelText: l10n.level),
                    items: state.levels
                        .map(
                          (l) => DropdownMenuItem(
                            value: l.id,
                            child: Text(
                              LocaleHelper.localizedField(
                                context: context,
                                ar: l.titleAr,
                                en: l.titleEn,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged:
                        isSaving ? null : (v) => setState(() => _levelId = v),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: isSaving || _waveId == null
                  ? null
                  : () {
                      context.read<UserManagementCubit>().enrollUser(
                            waveId: _waveId!,
                            userId: widget.userId,
                            levelId: _levelId,
                          );
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
            ),
          ],
        );
      },
    );
  }
}
