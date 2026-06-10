import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/shared/models/level_template.dart';
import 'package:demas_school/shared/widgets/admin_data_table.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import '../cubit/level_cubit.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LevelCubit>()..loadLevels(activeOnly: false),
      child: const _LevelsView(),
    );
  }
}

class _LevelsView extends StatelessWidget {
  const _LevelsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-levels',
        onPressed: () => context.push('/admin/levels/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n.createLevel),
        backgroundColor: AppColors.ctaBlack,
        foregroundColor: AppColors.textOnDark,
      ),
      body: BlocBuilder<LevelCubit, LevelState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == LevelViewStatus.loading,
            error: state.errorMessage,
            isEmpty: state.levels.isEmpty,
            onRetry: () => context.read<LevelCubit>().loadLevels(activeOnly: false),
            child: ListView(
              padding: const EdgeInsets.all(AppColors.spacingLg),
              children: [
                Text(
                  l10n.levels,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppColors.spacingMd),
                AdminDataTable<LevelTemplate>(
                  items: state.levels,
                  onTap: (level) => context.push('/admin/levels/${level.id}'),
                  columns: [
                    AdminTableColumn(
                      label: l10n.level,
                      cellBuilder: (l) => Text(
                        LocaleHelper.localizedField(
                          context: context,
                          ar: l.titleAr,
                          en: l.titleEn,
                        ),
                      ),
                    ),
                    AdminTableColumn(
                      label: l10n.description,
                      cellBuilder: (l) => Text(l.description ?? '—'),
                    ),
                    AdminTableColumn(
                      label: 'Order',
                      cellBuilder: (l) => Text('${l.sortOrder}'),
                    ),
                  ],
                  trailingBuilder: (l) => PopupMenuButton(
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(l10n.edit),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.delete),
                      ),
                    ],
                    onSelected: (value) async {
                      if (value == 'edit') {
                        context.push('/admin/levels/${l.id}');
                      } else if (value == 'delete') {
                        await context.read<LevelCubit>().deleteLevel(l.id);
                      }
                    },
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
