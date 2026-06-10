import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/features/calendar/view/calendar_screen.dart';
import 'package:demas_school/features/home/view/home_screen.dart';
import 'package:demas_school/features/lessons/view/lessons_list_screen.dart';
import 'package:demas_school/features/profile/view/profile_screen.dart';
import 'package:demas_school/features/scores/view/scores_screen.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StudentShell extends StatelessWidget {
  const StudentShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: NavigationBar(
            height: 64,
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.ctaBlack,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: navigationShell.goBranch,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home, color: Colors.white),
                label: l10n.home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book, color: Colors.white),
                label: l10n.lessons,
              ),
              NavigationDestination(
                icon: const Icon(Icons.calendar_month_outlined),
                selectedIcon:
                    const Icon(Icons.calendar_month, color: Colors.white),
                label: l10n.calendar,
              ),
              NavigationDestination(
                icon: const Icon(Icons.leaderboard_outlined),
                selectedIcon:
                    const Icon(Icons.leaderboard, color: Colors.white),
                label: l10n.scores,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person, color: Colors.white),
                label: l10n.profile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const HomeScreen();
}

class StudentLessonsScreen extends StatelessWidget {
  const StudentLessonsScreen({super.key});

  @override
  Widget build(BuildContext context) => const LessonsListScreen();
}

class StudentCalendarScreen extends StatelessWidget {
  const StudentCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => const CalendarScreen();
}

class StudentScoresScreen extends StatelessWidget {
  const StudentScoresScreen({super.key});

  @override
  Widget build(BuildContext context) => const ScoresScreen();
}

class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const ProfileScreen();
}
