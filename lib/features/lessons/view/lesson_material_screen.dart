import 'package:cached_network_image/cached_network_image.dart';
import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/lessons/cubit/lesson_detail_cubit.dart';
import 'package:demas_school/features/lessons/cubit/lesson_detail_state.dart';
import 'package:demas_school/shared/extensions/context_extensions.dart';
import 'package:demas_school/shared/models/enums.dart';
import 'package:demas_school/shared/models/material_block.dart';
import 'package:demas_school/shared/widgets/error_widget.dart';
import 'package:demas_school/shared/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:url_launcher/url_launcher.dart';

class LessonMaterialScreen extends StatelessWidget {
  const LessonMaterialScreen({super.key, required this.waveLessonId});

  final String waveLessonId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LessonDetailCubit(
        waveRepository: getIt(),
        lessonRepository: getIt(),
      )..load(waveLessonId),
      child: _LessonMaterialView(waveLessonId: waveLessonId),
    );
  }
}

class _LessonMaterialView extends StatelessWidget {
  const _LessonMaterialView({required this.waveLessonId});

  final String waveLessonId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.materials)),
      backgroundColor: AppColors.background,
      body: BlocBuilder<LessonDetailCubit, LessonDetailState>(
        builder: (context, state) {
          return switch (state.status) {
            LessonDetailStatus.initial ||
            LessonDetailStatus.loading =>
              const LoadingWidget(),
            LessonDetailStatus.error => AppErrorWidget(
                message: state.errorMessage,
                onRetry: () =>
                    context.read<LessonDetailCubit>().load(waveLessonId),
              ),
            LessonDetailStatus.loaded => !state.isUnlocked
                ? Center(child: Text(l10n.lessonLocked))
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: state.materials.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppColors.spacingMd),
                    itemBuilder: (context, index) =>
                        _MaterialBlockWidget(block: state.materials[index]),
                  ),
          };
        },
      ),
    );
  }
}

class _MaterialBlockWidget extends StatelessWidget {
  const _MaterialBlockWidget({required this.block});

  final MaterialBlock block;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final payload = block.payload;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (block.blockType) {
          MaterialBlockType.image => payload['url'] != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: payload['url'] as String,
                    fit: BoxFit.cover,
                  ),
                )
              : const SizedBox.shrink(),
          MaterialBlockType.video => payload['url'] != null
              ? ListTile(
                  leading: const Icon(Icons.play_circle),
                  title: Text(payload['url'] as String),
                  onTap: () => launchUrl(Uri.parse(payload['url'] as String)),
                )
              : const SizedBox.shrink(),
          MaterialBlockType.link => ListTile(
              leading: const Icon(Icons.link),
              title: Text(payload['url'] as String? ?? ''),
              trailing: TextButton(
                onPressed: () {
                  final url = payload['url'] as String?;
                  if (url != null) launchUrl(Uri.parse(url));
                },
                child: Text(l10n.openLink),
              ),
            ),
          MaterialBlockType.pdf => ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: Text(payload['url'] as String? ?? 'PDF'),
              onTap: () {
                final url = payload['url'] as String?;
                if (url != null) launchUrl(Uri.parse(url));
              },
            ),
          MaterialBlockType.richtext => _RichTextBlock(payload: payload),
          MaterialBlockType.composite => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (payload['caption'] != null) Text(payload['caption'] as String),
                if (payload['html'] != null)
                  Text(payload['html'] as String),
              ],
            ),
        },
      ),
    );
  }
}

class _RichTextBlock extends StatelessWidget {
  const _RichTextBlock({required this.payload});

  final Map<String, dynamic> payload;

  @override
  Widget build(BuildContext context) {
    final delta = payload['delta'];
    if (delta is List) {
      final doc = Document.fromJson(delta.cast<Map<String, dynamic>>());
      final controller = QuillController(
        document: doc,
        selection: const TextSelection.collapsed(offset: 0),
      );
      controller.readOnly = true;
      return QuillEditor.basic(controller: controller);
    }
    return Text(payload['html'] as String? ?? payload['text'] as String? ?? '');
  }
}
