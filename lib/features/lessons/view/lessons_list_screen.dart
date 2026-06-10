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

class LessonsListScreen extends StatelessWidget {
  const LessonsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(
        profileRepository: getIt(),
        waveRepository: getIt(),
      )..load(),
      child: const _LessonsListView(),
    );
  }
}

class _LessonsListView extends StatelessWidget {
  const _LessonsListView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.lessons)),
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
                  final title = template?.titleFor(context.localeCode) ?? '';
                  final unlocked = wl.isUnlockedAt(DateTime.now());
                  return TaskTile(
                    title: title,
                    durationLabel: template != null
                        ? l10n.duration(template.durationMinutes)
                        : '',
                    isUnlocked: unlocked,
                    onTap: unlocked
                        ? () => context.push('/lesson/${wl.id}')
                        : null,
                  );
                },
              ),
          };
        },
      ),
    );
  }
}
