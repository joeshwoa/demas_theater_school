import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/admin/grades/cubit/lesson_grading_cubit.dart';
import 'package:demas_school/features/admin/grades/cubit/score_category_cubit.dart';
import 'package:demas_school/features/admin/grades/view/lesson_grading_tab.dart';
import 'package:demas_school/features/admin/grades/view/score_categories_tab.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminGradesScreen extends StatelessWidget {
  const AdminGradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<ScoreCategoryCubit>()..load(),
        ),
        BlocProvider(
          create: (_) => getIt<LessonGradingCubit>()..load(),
        ),
      ],
      child: const _GradesView(),
    );
  }
}

class _GradesView extends StatelessWidget {
  const _GradesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.grades),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.scoreCategories),
              Tab(text: l10n.enterScores),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ScoreCategoriesTab(onAdd: () => _showAddCategory(context)),
            const LessonGradingTab(),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddCategory(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final nameAr = TextEditingController();
    final nameEn = TextEditingController();
    final maxScore = TextEditingController(text: '10');
    final weight = TextEditingController(text: '1');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.add),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameAr,
              decoration: InputDecoration(labelText: '${l10n.grade} (AR)'),
            ),
            TextField(
              controller: nameEn,
              decoration: InputDecoration(labelText: '${l10n.grade} (EN)'),
            ),
            TextField(
              controller: maxScore,
              decoration: InputDecoration(labelText: l10n.maxScore),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: weight,
              decoration: InputDecoration(labelText: l10n.weight),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await context.read<ScoreCategoryCubit>().createGlobalCategory(
                    nameAr: nameAr.text,
                    nameEn: nameEn.text,
                    maxScore: double.tryParse(maxScore.text) ?? 10,
                    weight: double.tryParse(weight.text) ?? 1,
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
