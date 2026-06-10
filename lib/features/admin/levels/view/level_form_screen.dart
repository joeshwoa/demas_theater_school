import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/shared/widgets/admin_form_layout.dart';
import '../cubit/level_cubit.dart';

class LevelFormRoute extends StatelessWidget {
  const LevelFormRoute({super.key, this.levelId});

  final String? levelId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LevelCubit>(),
      child: LevelFormScreen(levelId: levelId),
    );
  }
}

class LevelFormScreen extends StatefulWidget {
  const LevelFormScreen({super.key, this.levelId});

  final String? levelId;

  @override
  State<LevelFormScreen> createState() => _LevelFormScreenState();
}

class _LevelFormScreenState extends State<LevelFormScreen> {
  final _titleArController = TextEditingController();
  final _titleEnController = TextEditingController();
  final _descController = TextEditingController();
  final _sortController = TextEditingController(text: '0');
  bool _isActive = true;
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (widget.levelId != null) {
      context.read<LevelCubit>().loadLevel(widget.levelId!).then((_) {
        final level = context.read<LevelCubit>().state.selectedLevel;
        if (level != null && mounted) {
          _titleArController.text = level.titleAr;
          _titleEnController.text = level.titleEn;
          _descController.text = level.description ?? '';
          _sortController.text = '${level.sortOrder}';
          _isActive = level.isActive;
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _titleArController.dispose();
    _titleEnController.dispose();
    _descController.dispose();
    _sortController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await context.read<LevelCubit>().saveLevel(
          id: widget.levelId,
          titleAr: _titleArController.text,
          titleEn: _titleEnController.text,
          description: _descController.text,
          sortOrder: int.tryParse(_sortController.text) ?? 0,
          isActive: _isActive,
        );
    if (mounted) {
      setState(() => _saving = false);
      if (ok) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.levelId != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEdit ? l10n.edit : l10n.createLevel),
        backgroundColor: AppColors.mintGreenLight,
      ),
      body: AdminFormLayout(
        children: [
          TextField(
            controller: _titleArController,
            decoration: InputDecoration(labelText: '${l10n.level} (AR)'),
            textDirection: TextDirection.rtl,
          ),
          TextField(
            controller: _titleEnController,
            decoration: InputDecoration(labelText: '${l10n.level} (EN)'),
          ),
          TextField(
            controller: _descController,
            decoration: InputDecoration(labelText: l10n.description),
            maxLines: 3,
          ),
          TextField(
            controller: _sortController,
            decoration: const InputDecoration(labelText: 'Sort order'),
            keyboardType: TextInputType.number,
          ),
          AdminSwitchField(
            title: l10n.active,
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ctaBlack,
              foregroundColor: AppColors.textOnDark,
              minimumSize: const Size.fromHeight(52),
            ),
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
