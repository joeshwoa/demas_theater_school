import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/admin/reports/cubit/reports_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsCubit(
        reportRepository: getIt(),
        waveRepository: getIt(),
        levelRepository: getIt(),
        profileRepository: getIt(),
      )..loadFilterOptions(),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.reports)),
      body: BlocBuilder<ReportsCubit, ReportsState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == ReportsStatus.loading,
            error: state.errorMessage,
            isEmpty: state.rankings.isEmpty,
            onRetry: () => context.read<ReportsCubit>().loadFilterOptions(),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (state.waves.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: state.filters.waveId,
                    decoration: InputDecoration(labelText: l10n.wave),
                    items: state.waves
                        .map((w) => DropdownMenuItem(value: w.id, child: Text(w.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        context.read<ReportsCubit>().updateFilters(
                              state.filters.copyWith(waveId: v, categoryId: null),
                            );
                        context.read<ReportsCubit>().applyFilters();
                      }
                    },
                  ),
                const SizedBox(height: 12),
                if (state.categories.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    value: state.filters.categoryId,
                    decoration: InputDecoration(labelText: l10n.scoreCategory),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.overallScore)),
                      ...state.categories.map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            LocaleHelper.localizedField(
                              context: context,
                              ar: c.nameAr,
                              en: c.nameEn,
                            ),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      context.read<ReportsCubit>().updateFilters(
                            state.filters.copyWith(categoryId: v),
                          );
                      context.read<ReportsCubit>().applyFilters();
                    },
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      barGroups: state.rankings.take(8).toList().asMap().entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value.overallScore,
                              color: AppColors.accentGreen,
                              width: 16,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ...state.rankings.map(
                  (r) => ListTile(
                    title: Text(r.userId.substring(0, 8)),
                    trailing: Text(r.overallScore.toStringAsFixed(1)),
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
