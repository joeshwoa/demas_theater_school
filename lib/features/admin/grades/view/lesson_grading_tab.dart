import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/admin/grades/cubit/lesson_grading_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/score_category.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LessonGradingTab extends StatelessWidget {
  const LessonGradingTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<LessonGradingCubit, LessonGradingState>(
      builder: (context, state) {
        final lessonCategories =
            context.read<LessonGradingCubit>().categoriesForSelectedLesson();

        return AsyncStateView(
          isLoading: state.status == LessonGradingStatus.loading,
          error: state.errorMessage,
          isEmpty: state.waveLessons.isEmpty,
          onRetry: () => context.read<LessonGradingCubit>().load(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownButtonFormField<String>(
                value: state.selectedWaveId,
                decoration: InputDecoration(labelText: l10n.wave),
                items: state.waves
                    .map((w) => DropdownMenuItem(value: w.id, child: Text(w.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    context.read<LessonGradingCubit>().selectWave(v);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: state.selectedWaveLessonId,
                decoration: InputDecoration(labelText: l10n.selectLesson),
                items: state.waveLessons
                    .map(
                      (wl) => DropdownMenuItem(
                        value: wl.id,
                        child: Text(
                          wl.lessonTemplate != null
                              ? LocaleHelper.localizedField(
                                  context: context,
                                  ar: wl.lessonTemplate!.titleAr,
                                  en: wl.lessonTemplate!.titleEn,
                                )
                              : wl.id.substring(0, 8),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    context.read<LessonGradingCubit>().selectLesson(v);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: state.selectedUserId,
                decoration: InputDecoration(labelText: l10n.user),
                items: state.profiles
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(p.fullName ?? p.email),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    context.read<LessonGradingCubit>().selectUser(v);
                  }
                },
              ),
              const SizedBox(height: 20),
              if (lessonCategories.isEmpty)
                Text(
                  l10n.noCategoriesForLesson,
                  style: const TextStyle(color: AppColors.textSecondary),
                )
              else
                ...lessonCategories.map(
                  (cat) => _ScoreEntryCard(
                    category: cat,
                    existingScore: _scoreForCategory(
                      state,
                      context.read<LessonGradingCubit>().globalCategoryIdFor(cat),
                    ),
                    onSave: (score) => context.read<LessonGradingCubit>().saveScore(
                          categoryId: context
                              .read<LessonGradingCubit>()
                              .globalCategoryIdFor(cat),
                          score: score,
                        ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  double? _scoreForCategory(LessonGradingState state, String globalCategoryId) {
    for (final s in state.lessonScores) {
      if (s.categoryId == globalCategoryId) return s.score;
    }
    return null;
  }
}

class _ScoreEntryCard extends StatefulWidget {
  const _ScoreEntryCard({
    required this.category,
    required this.existingScore,
    required this.onSave,
  });

  final ScoreCategory category;
  final double? existingScore;
  final Future<bool> Function(double score) onSave;

  @override
  State<_ScoreEntryCard> createState() => _ScoreEntryCardState();
}

class _ScoreEntryCardState extends State<_ScoreEntryCard> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.existingScore?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _ScoreEntryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.existingScore != oldWidget.existingScore) {
      _controller.text = widget.existingScore?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleHelper.localizedField(
                context: context,
                ar: widget.category.nameAr,
                en: widget.category.nameEn,
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      labelText: l10n.grade,
                      hintText: '0–${widget.category.maxScore}',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () async {
                    final score = double.tryParse(_controller.text);
                    if (score == null) return;
                    await widget.onSave(score);
                  },
                  child: Text(l10n.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
