import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/quizzes/cubit/quiz_cubit.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/widgets/app_button.dart';
import 'package:demas_school/shared/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.quizId, required this.waveId});

  final String quizId;
  final String waveId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuizCubit(quizRepository: getIt())..loadQuizById(quizId),
      child: _QuizView(waveId: waveId),
    );
  }
}

class _QuizView extends StatelessWidget {
  const _QuizView({required this.waveId});

  final String waveId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        if (state.status == QuizViewStatus.loading) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.test)),
            body: const LoadingWidget(),
          );
        }

        final question = state.currentQuestion;
        if (question == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.test)),
            body: Center(child: Text(l10n.noData)),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.test),
            actions: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('${state.remainingSeconds ~/ 60}:${(state.remainingSeconds % 60).toString().padLeft(2, '0')}'),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: (state.currentIndex + 1) / state.questions.length,
                  backgroundColor: AppColors.chipBg,
                  color: AppColors.accentGreen,
                ),
                const SizedBox(height: 20),
                Text(
                  question.question.questionAr,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: question.options.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final option = question.options[index];
                      final selected = state.selectedOptionId == option.id;
                      return Material(
                        color: selected ? AppColors.mint : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: ListTile(
                          title: Text(option.optionAr),
                          onTap: () => context.read<QuizCubit>().selectOption(option.id),
                        ),
                      );
                    },
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<QuizCubit>().skipQuestion(),
                  child: Text(l10n.skip),
                ),
                AppButton(
                  label: l10n.nextQuestion,
                  onPressed: () {
                    context.read<QuizCubit>().nextQuestion();
                    if (state.isLastQuestion) {
                      context.read<QuizCubit>().submitAttempt(waveId: waveId);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
