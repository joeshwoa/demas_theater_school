import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/admin/announcements/cubit/admin_announcement_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminAnnouncementsScreen extends StatelessWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminAnnouncementCubit(
        announcementRepository: getIt(),
        waveRepository: getIt(),
        authRepository: getIt(),
      )..loadAnnouncements(),
      child: const _AdminAnnouncementsView(),
    );
  }
}

class _AdminAnnouncementsView extends StatelessWidget {
  const _AdminAnnouncementsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.announcements)),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-admin-announcements',
        onPressed: () => _showCreateDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<AdminAnnouncementCubit, AdminAnnouncementState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == AdminAnnouncementStatus.loading,
            error: state.errorMessage,
            isEmpty: state.announcements.isEmpty,
            onRetry: () => context.read<AdminAnnouncementCubit>().loadAnnouncements(),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: state.announcements.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final a = state.announcements[index];
                return ListTile(
                  tileColor: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: Text(a.titleAr),
                  subtitle: Text(a.bodyAr, maxLines: 2, overflow: TextOverflow.ellipsis),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final titleAr = TextEditingController();
    final bodyAr = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.add),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleAr, decoration: const InputDecoration(labelText: 'Title AR')),
            TextField(controller: bodyAr, decoration: const InputDecoration(labelText: 'Body AR'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () async {
              await context.read<AdminAnnouncementCubit>().saveAnnouncement(
                    titleAr: titleAr.text,
                    titleEn: titleAr.text,
                    bodyAr: bodyAr.text,
                    bodyEn: bodyAr.text,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
