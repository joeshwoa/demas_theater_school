import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/core/utils/locale_helper.dart';
import 'package:demas_school/features/admin/lessons/cubit/lesson_editor_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/widgets/admin_form_layout.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LessonFormScreen extends StatefulWidget {
  const LessonFormScreen({super.key, this.lessonId});

  final String? lessonId;

  @override
  State<LessonFormScreen> createState() => _LessonFormScreenState();
}

class _LessonFormScreenState extends State<LessonFormScreen> {
  final _titleAr = TextEditingController();
  final _titleEn = TextEditingController();
  final _description = TextEditingController();
  final _duration = TextEditingController(text: '60');
  final _attendancePoints = TextEditingController(text: '10');
  final _sortOrder = TextEditingController(text: '0');
  final _instructor = TextEditingController();

  String? _levelId;
  bool _isActive = true;
  bool _gradingEnabled = true;
  final Set<String> _selectedCategoryIds = {};

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final cubit = context.read<LessonEditorCubit>();
    if (widget.lessonId != null) {
      cubit.loadLesson(widget.lessonId!).then((_) => _populateFromState());
    } else {
      cubit.loadLessons().then((_) => _populateFromState());
    }
  }

  void _populateFromState() {
    final state = context.read<LessonEditorCubit>().state;
    if (_levelId == null && state.levels.isNotEmpty) {
      _levelId = state.levels.first.id;
    }
    final lesson = state.selectedLesson;
    if (lesson != null) {
      _titleAr.text = lesson.titleAr;
      _titleEn.text = lesson.titleEn;
      _description.text = lesson.description ?? '';
      _duration.text = '${lesson.durationMinutes}';
      _attendancePoints.text = '${lesson.defaultAttendancePoints}';
      _sortOrder.text = '${lesson.sortOrder}';
      _instructor.text = lesson.instructorName ?? '';
      _levelId = lesson.levelId;
      _isActive = lesson.isActive;
      _gradingEnabled = lesson.gradingEnabled;
      _selectedCategoryIds
        ..clear()
        ..addAll(lesson.categoryIds);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleAr.dispose();
    _titleEn.dispose();
    _description.dispose();
    _duration.dispose();
    _attendancePoints.dispose();
    _sortOrder.dispose();
    _instructor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isNew = widget.lessonId == null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isNew ? l10n.createLesson : l10n.edit),
      ),
      body: BlocBuilder<LessonEditorCubit, LessonEditorState>(
        builder: (context, state) {
          return AsyncStateView(
            isLoading: state.status == LessonEditorStatus.loading,
            error: state.errorMessage,
            isEmpty: false,
            onRetry: () {
              if (widget.lessonId != null) {
                context.read<LessonEditorCubit>().loadLesson(widget.lessonId!);
              } else {
                context.read<LessonEditorCubit>().loadLessons();
              }
            },
            child: AdminFormLayout(
              children: [
                DropdownButtonFormField<String>(
                  value: _levelId,
                  decoration: InputDecoration(labelText: l10n.level),
                  items: state.levels
                      .map(
                        (l) => DropdownMenuItem(
                          value: l.id,
                          child: Text(
                            LocaleHelper.localizedField(
                              context: context,
                              ar: l.titleAr,
                              en: l.titleEn,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _levelId = v),
                ),
                TextField(
                  controller: _titleAr,
                  decoration: InputDecoration(labelText: '${l10n.lesson} (AR)'),
                ),
                TextField(
                  controller: _titleEn,
                  decoration: InputDecoration(labelText: '${l10n.lesson} (EN)'),
                ),
                TextField(
                  controller: _description,
                  decoration: InputDecoration(labelText: l10n.description),
                  maxLines: 3,
                ),
                TextField(
                  controller: _duration,
                  decoration: InputDecoration(labelText: l10n.minutes),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _attendancePoints,
                  decoration: InputDecoration(labelText: l10n.attendancePoints),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _sortOrder,
                  decoration: const InputDecoration(labelText: 'Sort order'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: _instructor,
                  decoration: InputDecoration(labelText: l10n.courseTeacher),
                ),
                AdminSwitchField(
                  title: l10n.active,
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
                AdminSwitchField(
                  title: l10n.gradingEnabled,
                  subtitle: l10n.gradingEnabledHint,
                  value: _gradingEnabled,
                  onChanged: (v) => setState(() => _gradingEnabled = v),
                ),
                if (_gradingEnabled) ...[
                  const SizedBox(height: 8),
                  Text(l10n.selectCategories,
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.skillCategories.map((cat) {
                      final selected = _selectedCategoryIds.contains(cat.id);
                      return FilterChip(
                        label: Text(
                          LocaleHelper.localizedField(
                            context: context,
                            ar: cat.nameAr,
                            en: cat.nameEn,
                          ),
                        ),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedCategoryIds.add(cat.id);
                            } else {
                              _selectedCategoryIds.remove(cat.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
                FilledButton(
                  onPressed: state.status == LessonEditorStatus.saving
                      ? null
                      : () => _save(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ctaBlack,
                    foregroundColor: AppColors.textOnDark,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(l10n.save),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    if (_levelId == null) return;
    final ok = await context.read<LessonEditorCubit>().saveLesson(
          id: widget.lessonId,
          levelId: _levelId!,
          titleAr: _titleAr.text,
          titleEn: _titleEn.text,
          description: _description.text.isEmpty ? null : _description.text,
          durationMinutes: int.tryParse(_duration.text) ?? 60,
          defaultAttendancePoints: int.tryParse(_attendancePoints.text) ?? 10,
          sortOrder: int.tryParse(_sortOrder.text) ?? 0,
          instructorName:
              _instructor.text.isEmpty ? null : _instructor.text,
          isActive: _isActive,
          gradingEnabled: _gradingEnabled,
          categoryIds: _selectedCategoryIds.toList(),
        );
    if (ok && context.mounted) context.pop();
  }
}

class LessonFormRoute extends StatelessWidget {
  const LessonFormRoute({super.key, this.lessonId});

  final String? lessonId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LessonEditorCubit>(),
      child: LessonFormScreen(lessonId: lessonId),
    );
  }
}
