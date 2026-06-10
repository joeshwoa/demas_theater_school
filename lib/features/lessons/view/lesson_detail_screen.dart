import 'package:cached_network_image/cached_network_image.dart';
import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/lessons/cubit/lesson_detail_cubit.dart';
import 'package:demas_school/features/lessons/cubit/lesson_detail_state.dart';
import 'package:demas_school/shared/extensions/context_extensions.dart';
import 'package:demas_school/shared/widgets/app_button.dart';
import 'package:demas_school/shared/widgets/error_widget.dart';
import 'package:demas_school/shared/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class LessonDetailScreen extends StatelessWidget {
  const LessonDetailScreen({super.key, required this.waveLessonId});

  final String waveLessonId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LessonDetailCubit(
        waveRepository: getIt(),
        lessonRepository: getIt(),
      )..load(waveLessonId),
      child: const _LessonDetailView(),
    );
  }
}

class _LessonDetailView extends StatelessWidget {
  const _LessonDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<LessonDetailCubit, LessonDetailState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: switch (state.status) {
            LessonDetailStatus.initial ||
            LessonDetailStatus.loading =>
              const LoadingWidget(),
            LessonDetailStatus.error => AppErrorWidget(
                message: state.errorMessage,
                onRetry: () {},
              ),
            LessonDetailStatus.loaded => _buildContent(context, state),
          },
          bottomNavigationBar: state.status == LessonDetailStatus.loaded
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: AppButton(
                      label: state.isUnlocked
                          ? l10n.startLesson
                          : l10n.lessonLocked,
                      onPressed: state.isUnlocked
                          ? () => context.push(
                                '/lesson/${state.waveLesson!.id}/materials',
                              )
                          : null,
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, LessonDetailState state) {
    final l10n = context.l10n;
    final template = state.lessonTemplate!;
    final locale = context.localeCode;
    final title = template.titleFor(locale);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: template.thumbnailUrl != null
                ? CachedNetworkImage(
                    imageUrl: template.thumbnailUrl!,
                    fit: BoxFit.cover,
                  )
                : Container(color: AppColors.mint),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.star, color: AppColors.star, size: 18),
                  const SizedBox(width: 4),
                  Text(l10n.rating),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time, size: 18),
                  const SizedBox(width: 4),
                  Text(l10n.duration(template.durationMinutes)),
                ],
              ),
              if (!state.isUnlocked) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.unlocksAt(
                    DateFormat.yMMMd(locale).add_jm().format(
                          state.waveLesson!.scheduledAt.toLocal(),
                        ),
                  ),
                  style: const TextStyle(color: AppColors.warning),
                ),
              ],
              const SizedBox(height: 20),
              if (template.instructorName != null)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: template.instructorAvatarUrl != null
                          ? NetworkImage(template.instructorAvatarUrl!)
                          : null,
                      child: template.instructorAvatarUrl == null
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(template.instructorName!),
                    subtitle: Text(l10n.courseTeacher),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                l10n.courseSkills,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: template.tags
                    .map(
                      (tag) => Chip(
                        label: Text(tag),
                        backgroundColor: AppColors.chipBg,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.description,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(template.description ?? ''),
              const SizedBox(height: 100),
            ]),
          ),
        ),
      ],
    );
  }
}
