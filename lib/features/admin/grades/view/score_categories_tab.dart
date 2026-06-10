import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/admin/grades/cubit/score_category_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/score_category.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ScoreCategoriesTab extends StatelessWidget {
  const ScoreCategoriesTab({super.key, this.onAdd});

  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ScoreCategoryCubit, ScoreCategoryState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: onAdd != null
              ? FloatingActionButton(
                  heroTag: 'fab-admin-score-categories',
                  onPressed: onAdd,
                  child: const Icon(Icons.add),
                )
              : null,
          body: AsyncStateView(
          isLoading: state.status == ScoreCategoryStatus.loading,
          error: state.errorMessage,
          isEmpty: state.globalCategories.isEmpty,
          onRetry: () => context.read<ScoreCategoryCubit>().load(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                l10n.scoreCategories,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(l10n.globalCategories, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              ...state.skillGlobals.map(
                (c) => _CategoryTile(
                  category: c,
                  onEdit: () => _showEditCategory(context, c, isGlobal: true),
                ),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String?>(
                value: state.selectedWaveId,
                decoration: InputDecoration(labelText: l10n.waveOverrides),
                items: [
                  const DropdownMenuItem(value: null, child: Text('—')),
                  ...state.waves.map(
                    (w) => DropdownMenuItem(value: w.id, child: Text(w.name)),
                  ),
                ],
                onChanged: (v) =>
                    context.read<ScoreCategoryCubit>().selectWave(v),
              ),
              if (state.selectedWaveId != null) ...[
                const SizedBox(height: 12),
                Text(l10n.effectiveCategories,
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                ...state.effectiveCategories
                    .where((c) => !c.isAttendance)
                    .map(
                      (c) => _CategoryTile(
                        category: c,
                        subtitle: c.isWaveOverride ? l10n.waveOverride : null,
                        onEdit: c.isWaveOverride
                            ? () => _showEditCategory(context, c, isGlobal: false)
                            : () => _showCreateOverride(context, c),
                      ),
                    ),
              ],
            ],
          ),
        ),
        );
      },
    );
  }

  Future<void> _showEditCategory(
    BuildContext context,
    ScoreCategory category, {
    required bool isGlobal,
  }) async {
    final l10n = AppLocalizations.of(context);
    final nameAr = TextEditingController(text: category.nameAr);
    final nameEn = TextEditingController(text: category.nameEn);
    final maxScore = TextEditingController(text: '${category.maxScore}');
    final weight = TextEditingController(text: '${category.weight}');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.edit),
        content: SingleChildScrollView(
          child: Column(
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
        ),
        actions: [
          if (!category.isAttendance)
            TextButton(
              onPressed: () async {
                await context.read<ScoreCategoryCubit>().deleteCategory(category.id);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(l10n.delete),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await context.read<ScoreCategoryCubit>().updateCategory(
                    category.id,
                    nameAr: nameAr.text,
                    nameEn: nameEn.text,
                    maxScore: double.tryParse(maxScore.text) ?? category.maxScore,
                    weight: double.tryParse(weight.text) ?? category.weight,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateOverride(
    BuildContext context,
    ScoreCategory global,
  ) async {
    final l10n = AppLocalizations.of(context);
    final nameAr = TextEditingController(text: global.nameAr);
    final nameEn = TextEditingController(text: global.nameEn);
    final maxScore = TextEditingController(text: '${global.maxScore}');
    final weight = TextEditingController(text: '${global.weight}');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.waveOverride),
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
              await context.read<ScoreCategoryCubit>().createWaveOverride(
                    baseCategoryId: global.id,
                    nameAr: nameAr.text,
                    nameEn: nameEn.text,
                    maxScore: double.tryParse(maxScore.text) ?? global.maxScore,
                    weight: double.tryParse(weight.text) ?? global.weight,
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

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    this.subtitle,
    this.onEdit,
  });

  final ScoreCategory category;
  final String? subtitle;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          LocaleHelper.localizedField(
            context: context,
            ar: category.nameAr,
            en: category.nameEn,
          ),
        ),
        subtitle: subtitle != null
            ? Text(subtitle!)
            : Text('${category.maxScore} · ${category.weight}x'),
        trailing: category.isAttendance
            ? const Icon(Icons.lock, color: AppColors.textSecondary)
            : IconButton(
                icon: const Icon(Icons.edit),
                onPressed: onEdit,
              ),
      ),
    );
  }
}
