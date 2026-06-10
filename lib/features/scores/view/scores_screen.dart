import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/scores/cubit/score_cubit.dart';
import 'package:demas_school/features/scores/cubit/score_state.dart';
import 'package:demas_school/shared/extensions/context_extensions.dart';
import 'package:demas_school/shared/models/user_category_total.dart';
import 'package:demas_school/shared/widgets/empty_widget.dart';
import 'package:demas_school/shared/widgets/error_widget.dart';
import 'package:demas_school/shared/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ScoresScreen extends StatelessWidget {
  const ScoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScoreCubit(scoreRepository: getIt())..load(),
      child: const _ScoresView(),
    );
  }
}

class _ScoresView extends StatelessWidget {
  const _ScoresView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.myScores)),
      body: BlocBuilder<ScoreCubit, ScoreState>(
        builder: (context, state) {
          return switch (state.status) {
            ScoreStatus.initial || ScoreStatus.loading => const LoadingWidget(),
            ScoreStatus.error => AppErrorWidget(
                message: state.errorMessage,
                onRetry: () => context.read<ScoreCubit>().load(),
              ),
            ScoreStatus.loaded when state.waveGroups.isEmpty =>
              EmptyWidget(message: l10n.noScores),
            ScoreStatus.loaded => ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: state.waveGroups.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final group = state.waveGroups[index];
                  return _WaveScoreCard(group: group);
                },
              ),
          };
        },
      ),
    );
  }
}

class _WaveScoreCard extends StatelessWidget {
  const _WaveScoreCard({required this.group});

  final WaveScoreGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: ExpansionTile(
        title: Text(
          group.waveName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          '${l10n.overallScore}: ${group.overallTotal.toStringAsFixed(1)}',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              children: [
                ...group.categories.map(
                  (c) => _ScoreRow(
                    label: _categoryLabel(context, c),
                    value: c.totalScore.toStringAsFixed(1),
                  ),
                ),
                if (group.lessonBreakdown.isNotEmpty) ...[
                  const Divider(),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.lessonScores,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ..._lessonRows(context, group.lessonBreakdown),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(BuildContext context, UserCategoryTotal total) {
    final cat = total.category;
    if (cat == null) return total.categoryId.substring(0, 8);
    return LocaleHelper.localizedField(
      context: context,
      ar: cat.nameAr,
      en: cat.nameEn,
    );
  }

  List<Widget> _lessonRows(
    BuildContext context,
    List<UserLessonScoreBreakdown> breakdown,
  ) {
    final byLesson = <String, List<UserLessonScoreBreakdown>>{};
    for (final row in breakdown) {
      byLesson.putIfAbsent(row.waveLessonId, () => []).add(row);
    }

    return byLesson.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.key.substring(0, 8),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ...entry.value.map(
              (r) => _ScoreRow(
                label: r.category != null
                    ? LocaleHelper.localizedField(
                        context: context,
                        ar: r.category!.nameAr,
                        en: r.category!.nameEn,
                      )
                    : r.categoryId.substring(0, 8),
                value: r.score.toStringAsFixed(1),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
