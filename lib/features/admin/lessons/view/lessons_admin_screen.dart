import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/shared/models/lesson_template.dart';
import 'package:demas_school/shared/widgets/admin_data_table.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import '../cubit/lesson_editor_cubit.dart';

class LessonsAdminScreen extends StatelessWidget {
  const LessonsAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LessonEditorCubit>()..loadLessons(),
      child: const _LessonsAdminView(),
    );
  }
}

class _LessonsAdminView extends StatelessWidget {
  const _LessonsAdminView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-lessons',
        onPressed: () => context.push('/admin/lessons/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n.createLesson),
        backgroundColor: AppColors.ctaBlack,
        foregroundColor: AppColors.textOnDark,
      ),
      body: BlocBuilder<LessonEditorCubit, LessonEditorState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == LessonEditorStatus.loading,
            error: state.errorMessage,
            isEmpty: state.lessons.isEmpty,
            onRetry: () => context.read<LessonEditorCubit>().loadLessons(),
            child: ListView(
              padding: const EdgeInsets.all(AppColors.spacingLg),
              children: [
                Text(
                  l10n.lessons,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppColors.spacingMd),
                AdminDataTable<LessonTemplate>(
                  items: state.lessons,
                  onTap: (lesson) => context.push('/admin/lessons/${lesson.id}'),
                  columns: [
                    AdminTableColumn(
                      label: l10n.lesson,
                      cellBuilder: (l) => Text(
                        LocaleHelper.localizedField(
                          context: context,
                          ar: l.titleAr,
                          en: l.titleEn,
                        ),
                      ),
                    ),
                    AdminTableColumn(
                      label: l10n.minutes,
                      cellBuilder: (l) => Text('${l.durationMinutes}'),
                    ),
                    AdminTableColumn(
                      label: l10n.attendancePoints,
                      cellBuilder: (l) => Text('${l.defaultAttendancePoints}'),
                    ),
                  ],
                  trailingBuilder: (l) => IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => context.push('/admin/lessons/${l.id}'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
