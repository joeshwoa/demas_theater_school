import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/home/cubit/home_cubit.dart';
import 'package:demas_school/features/home/cubit/home_state.dart';
import 'package:demas_school/shared/extensions/context_extensions.dart';
import 'package:demas_school/shared/widgets/empty_widget.dart';
import 'package:demas_school/shared/widgets/error_widget.dart';
import 'package:demas_school/shared/widgets/loading_widget.dart';
import 'package:demas_school/shared/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(
        profileRepository: getIt(),
        waveRepository: getIt(),
      )..load(),
      child: const _CalendarView(),
    );
  }
}

class _CalendarView extends StatelessWidget {
  const _CalendarView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.calendar)),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return switch (state.status) {
            HomeStatus.initial || HomeStatus.loading => const LoadingWidget(),
            HomeStatus.error => AppErrorWidget(
                message: state.errorMessage,
                onRetry: () => context.read<HomeCubit>().load(),
              ),
            HomeStatus.noEnrollment => EmptyWidget(
                title: l10n.pendingAssignmentTitle,
                message: l10n.pendingAssignmentBody,
              ),
            HomeStatus.loaded => ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: state.levelLessons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final wl = state.levelLessons[index];
                  final template = wl.lessonTemplate;
                  final date = DateFormat.yMMMd(locale)
                      .add_jm()
                      .format(wl.scheduledAt.toLocal());
                  return TaskTile(
                    title: template?.titleFor(locale) ?? '',
                    durationLabel: date,
                    isUnlocked: wl.isUnlockedAt(DateTime.now()),
                    onTap: () => context.push('/lesson/${wl.id}'),
                  );
                },
              ),
          };
        },
      ),
    );
  }
}
