import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/announcements/cubit/announcement_cubit.dart';
import 'package:demas_school/features/announcements/cubit/announcement_state.dart';
import 'package:demas_school/shared/extensions/context_extensions.dart';
import 'package:demas_school/shared/widgets/empty_widget.dart';
import 'package:demas_school/shared/widgets/error_widget.dart';
import 'package:demas_school/shared/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    return BlocProvider(
      create: (_) => AnnouncementCubit(
        announcementRepository: getIt(),
        waveRepository: getIt(),
        userId: userId,
      )..load(),
      child: const _AnnouncementsView(),
    );
  }
}

class _AnnouncementsView extends StatelessWidget {
  const _AnnouncementsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.announcements)),
      backgroundColor: AppColors.background,
      body: BlocBuilder<AnnouncementCubit, AnnouncementState>(
        builder: (context, state) {
          return switch (state.status) {
            AnnouncementStatus.initial ||
            AnnouncementStatus.loading =>
              const LoadingWidget(),
            AnnouncementStatus.error => AppErrorWidget(
                message: state.errorMessage,
                onRetry: () => context.read<AnnouncementCubit>().load(),
              ),
            AnnouncementStatus.loaded when state.announcements.isEmpty =>
              EmptyWidget(message: l10n.noAnnouncements),
            AnnouncementStatus.loaded => ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: state.announcements.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final a = state.announcements[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.titleFor(locale),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(a.bodyFor(locale)),
                        ],
                      ),
                    ),
                  );
                },
              ),
          };
        },
      ),
    );
  }
}
