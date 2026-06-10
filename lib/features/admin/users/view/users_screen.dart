import 'package:cached_network_image/cached_network_image.dart';
import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/admin/users/cubit/user_management_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/profile.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserManagementCubit(
        profileRepository: getIt(),
        waveRepository: getIt(),
        levelRepository: getIt(),
      )..loadUsers(),
      child: const _UsersView(),
    );
  }
}

class _UsersView extends StatelessWidget {
  const _UsersView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.users)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-users',
        onPressed: () => context.push('/admin/users/new'),
        icon: const Icon(Icons.person_add),
        label: Text(l10n.createUser),
      ),
      body: BlocConsumer<UserManagementCubit, UserManagementState>(
        listener: (context, state) {
          if (state.status == UserManagementStatus.loaded &&
              state.lastEnrollSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.success)),
            );
          } else if (state.errorMessage != null &&
              state.status == UserManagementStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == UserManagementStatus.loading,
            error: state.status == UserManagementStatus.error
                ? state.errorMessage
                : null,
            isEmpty: state.profiles.isEmpty,
            onRetry: () => context.read<UserManagementCubit>().loadUsers(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
              itemCount: state.profiles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final p = state.profiles[index];
                return _UserListTile(profile: p, state: state);
              },
            ),
          );
        },
      ),
    );
  }
}

class _UserListTile extends StatelessWidget {
  const _UserListTile({
    required this.profile,
    required this.state,
  });

  final Profile profile;
  final UserManagementState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enrollment = state.enrollmentByUserId[profile.id];
    final isAdmin = profile.isAdmin;

    return ListTile(
      tileColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      leading: CircleAvatar(
        backgroundColor: AppColors.mint,
        backgroundImage: profile.avatarUrl != null
            ? CachedNetworkImageProvider(profile.avatarUrl!)
            : null,
        child: profile.avatarUrl == null
            ? Text(
                (profile.fullName?.isNotEmpty == true
                        ? profile.fullName![0]
                        : profile.email[0])
                    .toUpperCase(),
              )
            : null,
      ),
      title: Text(profile.fullName ?? profile.email),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(profile.email),
          if (profile.phone != null && profile.phone!.isNotEmpty)
            Text(
              '${l10n.phone}: ${profile.phone}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          if (profile.age != null)
            Text(
              '${l10n.age}: ${profile.age}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          if (isAdmin)
            Text(
              l10n.adminAccount,
              style: const TextStyle(
                color: AppColors.info,
                fontWeight: FontWeight.w600,
              ),
            )
          else if (enrollment?.waveName != null)
            Text(
              '${l10n.wave}: ${enrollment!.waveName}'
              '${enrollment.levelName != null ? ' · ${l10n.level}: ${enrollment.levelName}' : ''}',
              style: const TextStyle(
                color: AppColors.accentGreen,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            Text(
              l10n.awaitingAssignmentTitle,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          if (!profile.profileCompleted && !isAdmin)
            Text(
              l10n.profileIncomplete,
              style: const TextStyle(
                color: AppColors.warning,
                fontSize: 12,
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => context.push('/admin/users/${profile.id}'),
    );
  }
}
