import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/extensions/context_extensions.dart';
import '../../../shared/widgets/empty_widget.dart';
import '../../../shared/widgets/error_widget.dart';
import '../../../shared/widgets/lesson_card.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/task_tile.dart';
import '../../announcements/view/announcements_screen.dart';
import '../../lessons/view/lesson_detail_screen.dart';
import '../../lessons/view/lessons_list_screen.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(
        profileRepository: getIt(),
        waveRepository: getIt(),
      )..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding = ResponsiveLayout.horizontalPadding(context);

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: switch (state.status) {
              HomeStatus.initial || HomeStatus.loading => const LoadingWidget(),
              HomeStatus.error => AppErrorWidget(
                  message: state.errorMessage,
                  onRetry: () => context.read<HomeCubit>().load(),
                ),
              HomeStatus.noEnrollment => EmptyWidget(
                  title: l10n.pendingAssignmentTitle,
                  message: l10n.pendingAssignmentBody,
                  icon: Icons.hourglass_empty_rounded,
                ),
              HomeStatus.loaded => RefreshIndicator(
                  onRefresh: () => context.read<HomeCubit>().load(),
                  color: AppColors.mintDark,
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            padding,
                            8,
                            padding,
                            0,
                          ),
                          child: _HomeHeader(
                            avatarUrl: state.profile?.avatarUrl,
                            name: state.profile?.fullName,
                            onNotificationsTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const AnnouncementsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(padding, 24, padding, 0),
                          child: SectionHeader(
                            title: l10n.startNewGoal,
                            actionLabel: l10n.seeAll,
                            onActionTap: () {
                              final waveId = state.enrollment?.waveId;
                              final levelId = state.enrollment?.currentLevelId;
                              if (waveId != null && levelId != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const LessonsListScreen(),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                      if (state.levelLessons.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: padding),
                            child: EmptyWidget(message: l10n.noLessons),
                          ),
                        )
                      else
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 260,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(horizontal: padding),
                              itemCount: state.levelLessons.length,
                              itemBuilder: (context, index) {
                                final wl = state.levelLessons[index];
                                final lesson = wl.lessonTemplate;
                                if (lesson == null) {
                                  return const SizedBox.shrink();
                                }
                                return LessonCard(
                                  title: lesson.titleFor(context.localeCode),
                                  thumbnailUrl: lesson.thumbnailUrl,
                                  durationMinutes: lesson.durationMinutes,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => LessonDetailScreen(
                                          waveLessonId: wl.id,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(padding, 32, padding, 0),
                          child: SectionHeader(
                            title: l10n.dailyTasks,
                            actionLabel: l10n.seeAll,
                            onActionTap: () {
                              final waveId = state.enrollment?.waveId;
                              if (waveId != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const LessonsListScreen(),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                      if (state.dailyTasks.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: padding),
                            child: EmptyWidget(message: l10n.noTasks),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(padding, 0, padding, 100),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final wl = state.dailyTasks[index];
                                final lesson = wl.lessonTemplate;
                                if (lesson == null) {
                                  return const SizedBox.shrink();
                                }
                                final unlocked =
                                    wl.isUnlockedAt(DateTime.now());
                                return TaskTile(
                                  title: lesson.titleFor(context.localeCode),
                                  durationLabel: l10n.duration(
                                    lesson.durationMinutes,
                                  ),
                                  thumbnailUrl: lesson.thumbnailUrl,
                                  isUnlocked: unlocked,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => LessonDetailScreen(
                                          waveLessonId: wl.id,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              childCount: state.dailyTasks.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            },
          ),
        );
      },
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    this.avatarUrl,
    this.name,
    this.onNotificationsTap,
  });

  final String? avatarUrl;
  final String? name;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.mint,
          backgroundImage: avatarUrl != null && avatarUrl!.isNotEmpty
              ? CachedNetworkImageProvider(avatarUrl!)
              : null,
          child: avatarUrl == null || avatarUrl!.isEmpty
              ? Text(
                  (name?.isNotEmpty == true ? name![0] : '?').toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                )
              : null,
        ),
        const Spacer(),
        _HeaderIconButton(
          icon: Icons.search_rounded,
          onTap: () {},
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: Icons.notifications_none_rounded,
          showBadge: true,
          onTap: onNotificationsTap,
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    this.onTap,
    this.showBadge = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: AppColors.textPrimary),
              if (showBadge)
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.notificationBadge,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
