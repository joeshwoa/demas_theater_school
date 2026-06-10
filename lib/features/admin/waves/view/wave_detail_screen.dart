import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/shared/models/wave_lesson.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import '../cubit/wave_cubit.dart';

class WaveDetailScreen extends StatefulWidget {
  const WaveDetailScreen({super.key, required this.waveId});

  final String waveId;

  @override
  State<WaveDetailScreen> createState() => _WaveDetailScreenState();
}

class _WaveDetailScreenState extends State<WaveDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WaveCubit>()..loadWaveDetail(widget.waveId),
      child: _WaveDetailView(waveId: widget.waveId),
    );
  }
}

class _WaveDetailView extends StatelessWidget {
  const _WaveDetailView({required this.waveId});

  final String waveId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = DateFormat.yMMMd().add_Hm();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: BlocBuilder<WaveCubit, WaveState>(
          builder: (context, state) => Text(state.selectedWave?.name ?? l10n.wave),
        ),
        backgroundColor: AppColors.mintGreenLight,
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-wave-detail',
        onPressed: () => _scheduleLesson(context),
        icon: const Icon(Icons.schedule),
        label: Text(l10n.lesson),
        backgroundColor: AppColors.ctaBlack,
        foregroundColor: AppColors.textOnDark,
      ),
      body: BlocBuilder<WaveCubit, WaveState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == WaveStatusView.loading,
            error: state.errorMessage,
            isEmpty: false,
            onRetry: () => context.read<WaveCubit>().loadWaveDetail(waveId),
            child: ListView(
              padding: const EdgeInsets.all(AppColors.spacingLg),
              children: [
                if (state.selectedWave != null) ...[
                  Text(
                    state.selectedWave!.description ?? '',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppColors.spacingLg),
                ],
                Text(
                  l10n.lessons,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppColors.spacingMd),
                ...state.waveLessons.map((wl) {
                  final template = state.lessonTemplates
                      .where((t) => t.id == wl.lessonTemplateId)
                      .firstOrNull;
                  final title = template == null
                      ? wl.lessonTemplateId
                      : LocaleHelper.localizedField(
                          context: context,
                          ar: template.titleAr,
                          en: template.titleEn,
                        );
                  return _WaveLessonTile(
                    title: title,
                    scheduledAt: dateFormat.format(wl.scheduledAt),
                    isUnlocked: wl.isManuallyUnlocked,
                    onToggleUnlock: (value) => context
                        .read<WaveCubit>()
                        .toggleManualUnlock(wl.id, value),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _scheduleLesson(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<WaveCubit>();
    final state = cubit.state;
    if (state.lessonTemplates.isEmpty) return;

    String? selectedLesson = state.lessonTemplates.first.id;
    DateTime scheduledAt = DateTime.now().add(const Duration(days: 1));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.lesson),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedLesson,
                items: state.lessonTemplates
                    .map(
                      (t) => DropdownMenuItem(
                        value: t.id,
                        child: Text(
                          LocaleHelper.localizedField(
                            context: context,
                            ar: t.titleAr,
                            en: t.titleEn,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setDialogState(() => selectedLesson = v),
              ),
              ListTile(
                title: Text(dateFormatLabel(context, scheduledAt)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: ctx,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    initialDate: scheduledAt,
                  );
                  if (date == null) return;
                  if (!ctx.mounted) return;
                  final time = await showTimePicker(
                    context: ctx,
                    initialTime: TimeOfDay.fromDateTime(scheduledAt),
                  );
                  if (time == null) return;
                  setDialogState(() {
                    scheduledAt = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.save)),
          ],
        ),
      ),
    );

    if (ok == true && selectedLesson != null && context.mounted) {
      await cubit.scheduleLesson(
        waveId: waveId,
        lessonTemplateId: selectedLesson!,
        scheduledAt: scheduledAt,
      );
    }
  }

  String dateFormatLabel(BuildContext context, DateTime dt) {
    return DateFormat.yMMMd().add_Hm().format(dt);
  }
}

class _WaveLessonTile extends StatelessWidget {
  const _WaveLessonTile({
    required this.title,
    required this.scheduledAt,
    required this.isUnlocked,
    required this.onToggleUnlock,
  });

  final String title;
  final String scheduledAt;
  final bool isUnlocked;
  final ValueChanged<bool> onToggleUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppColors.spacingSm),
      child: ListTile(
        title: Text(title),
        subtitle: Text(scheduledAt),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.manualUnlock),
            Switch(value: isUnlocked, onChanged: onToggleUnlock),
          ],
        ),
      ),
    );
  }
}
