import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/shared/models/wave.dart';
import 'package:demas_school/shared/widgets/admin_data_table.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import '../cubit/wave_cubit.dart';

class WavesScreen extends StatelessWidget {
  const WavesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WaveCubit>()..loadWaves(),
      child: const _WavesView(),
    );
  }
}

class _WavesView extends StatelessWidget {
  const _WavesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-waves',
        onPressed: () => _showWaveDialog(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.createWave),
        backgroundColor: AppColors.ctaBlack,
        foregroundColor: AppColors.textOnDark,
      ),
      body: BlocBuilder<WaveCubit, WaveState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == WaveStatusView.loading,
            error: state.errorMessage,
            isEmpty: state.waves.isEmpty,
            onRetry: () => context.read<WaveCubit>().loadWaves(),
            child: ListView(
              padding: const EdgeInsets.all(AppColors.spacingLg),
              children: [
                Text(
                  l10n.waves,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppColors.spacingMd),
                AdminDataTable<Wave>(
                  items: state.waves,
                  onTap: (wave) => context.push('/admin/waves/${wave.id}'),
                  columns: [
                    AdminTableColumn(
                      label: l10n.wave,
                      cellBuilder: (w) => Text(w.name),
                    ),
                    AdminTableColumn(
                      label: 'Status',
                      cellBuilder: (w) => Chip(
                        label: Text(w.status.name),
                        backgroundColor: AppColors.mintGreenLight,
                      ),
                    ),
                    AdminTableColumn(
                      label: l10n.description,
                      cellBuilder: (w) => Text(w.description ?? '—'),
                    ),
                  ],
                  trailingBuilder: (w) => IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => context.push('/admin/waves/${w.id}'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showWaveDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    final descController = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.createWave),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: l10n.wave),
            ),
            TextField(
              controller: descController,
              decoration: InputDecoration(labelText: l10n.description),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await context.read<WaveCubit>().createWave(
            name: nameController.text,
            description: descController.text,
          );
    }
  }
}
