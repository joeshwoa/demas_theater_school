import 'dart:async';

import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/features/admin/announcements/view/admin_announcements_screen.dart';
import 'package:demas_school/features/admin/attendance/view/attendance_scanner_screen.dart';
import 'package:demas_school/features/admin/dashboard/view/admin_dashboard_screen.dart';
import 'package:demas_school/features/admin/grades/view/grades_screen.dart';
import 'package:demas_school/features/admin/invitations/view/invitations_screen.dart';
import 'package:demas_school/features/admin/levels/view/level_form_screen.dart';
import 'package:demas_school/features/admin/levels/view/levels_screen.dart'
    show LevelsScreen;
import 'package:demas_school/features/admin/lessons/view/lesson_form_screen.dart';
import 'package:demas_school/features/admin/lessons/view/lessons_admin_screen.dart'
    show LessonsAdminScreen;
import 'package:demas_school/features/admin/reports/view/reports_screen.dart';
import 'package:demas_school/features/admin/users/view/create_user_screen.dart';
import 'package:demas_school/features/admin/users/view/pending_users_screen.dart';
import 'package:demas_school/features/admin/users/view/user_detail_screen.dart';
import 'package:demas_school/features/admin/users/view/users_screen.dart';
import 'package:demas_school/features/auth/view/complete_profile_screen.dart';
import 'package:demas_school/features/admin/waves/view/wave_detail_screen.dart';
import 'package:demas_school/features/admin/waves/view/waves_screen.dart'
    show WavesScreen;
import 'package:demas_school/features/auth/cubit/auth_cubit.dart';
import 'package:demas_school/features/auth/view/login_screen.dart';
import 'package:demas_school/features/auth/view/signup_screen.dart';
import 'package:demas_school/features/lessons/view/lesson_detail_screen.dart';
import 'package:demas_school/features/lessons/view/lesson_material_screen.dart';
import 'package:demas_school/features/landing/view/web_landing_screen.dart';
import 'package:demas_school/features/onboarding/view/onboarding_screen.dart';
import 'package:demas_school/features/quizzes/view/quiz_screen.dart';
import 'package:demas_school/features/shell/admin_shell.dart';
import 'package:demas_school/features/student/view/student_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppRouter {
  AppRouter({required AuthCubit authCubit}) : _authCubit = authCubit {
    _router = GoRouter(
      initialLocation: kIsWeb ? '/' : '/onboarding',
      refreshListenable: GoRouterRefreshStream(_authCubit.stream),
      redirect: _redirect,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => kIsWeb
              ? const WebLandingScreen()
              : const OnboardingScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => kIsWeb
              ? const WebLandingScreen()
              : const OnboardingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/complete-profile',
          builder: (context, state) => const CompleteProfileScreen(),
        ),
        GoRoute(
          path: '/lesson/:waveLessonId',
          builder: (context, state) => LessonDetailScreen(
            waveLessonId: state.pathParameters['waveLessonId']!,
          ),
        ),
        GoRoute(
          path: '/lesson/:waveLessonId/materials',
          builder: (context, state) => LessonMaterialScreen(
            waveLessonId: state.pathParameters['waveLessonId']!,
          ),
        ),
        GoRoute(
          path: '/quiz/:quizId',
          builder: (context, state) => QuizScreen(
            quizId: state.pathParameters['quizId']!,
            waveId: state.uri.queryParameters['waveId'] ?? '',
          ),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              StudentShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const StudentHomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/lessons',
                  builder: (context, state) => const StudentLessonsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/calendar',
                  builder: (context, state) => const StudentCalendarScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/scores',
                  builder: (context, state) => const StudentScoresScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (context, state) => const StudentProfileScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AdminShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin',
                  builder: (context, state) => const AdminDashboardScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/waves',
                  builder: (context, state) => const WavesScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/levels',
                  builder: (context, state) => const LevelsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/lessons',
                  builder: (context, state) => const LessonsAdminScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/users',
                  builder: (context, state) => const AdminUsersScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/pending-users',
                  builder: (context, state) => const PendingUsersScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/invitations',
                  builder: (context, state) => const AdminInvitationsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/attendance',
                  builder: (context, state) => const AdminAttendanceScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/grades',
                  builder: (context, state) => const AdminGradesScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/reports',
                  builder: (context, state) => const AdminReportsScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/admin/announcements',
                  builder: (context, state) =>
                      const AdminAnnouncementsScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/admin/scan-qr',
          builder: (context, state) => const AttendanceScannerScreen(),
        ),
        GoRoute(
          path: '/admin/waves/:id',
          builder: (context, state) => WaveDetailScreen(
            waveId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/admin/levels/new',
          builder: (context, state) => const LevelFormRoute(),
        ),
        GoRoute(
          path: '/admin/levels/:id',
          builder: (context, state) => LevelFormRoute(
            levelId: state.pathParameters['id'],
          ),
        ),
        GoRoute(
          path: '/admin/lessons/new',
          builder: (context, state) => const LessonFormRoute(),
        ),
        GoRoute(
          path: '/admin/lessons/:id',
          builder: (context, state) => LessonFormRoute(
            lessonId: state.pathParameters['id'],
          ),
        ),
        GoRoute(
          path: '/admin/users/new',
          builder: (context, state) => const CreateUserRoute(),
        ),
        GoRoute(
          path: '/admin/users/:id',
          builder: (context, state) => UserDetailRoute(
            userId: state.pathParameters['id']!,
          ),
        ),
      ],
    );
  }

  final AuthCubit _authCubit;
  late final GoRouter _router;

  GoRouter get router => _router;

  Future<String?> _redirect(BuildContext context, GoRouterState state) async {
    final authState = _authCubit.state;
    final location = state.matchedLocation;

    final isAuthRoute = location == '/login' || location == '/signup';
    final isOnboarding = location == '/onboarding';
    final isLanding = location == '/' || (kIsWeb && isOnboarding);

    if (authState is AuthInitial || authState is AuthLoading) {
      return null;
    }

    if (authState is AuthAuthenticated) {
      final needsProfile = authState.needsProfileCompletion;
      final isCompleteProfile = location == '/complete-profile';

      if (isAuthRoute || isOnboarding || isLanding) {
        if (authState.isAdmin) return '/admin';
        if (needsProfile) return '/complete-profile';
        return '/home';
      }
      if (!authState.isAdmin && needsProfile && !isCompleteProfile) {
        return '/complete-profile';
      }
      if (!authState.isAdmin && !needsProfile && isCompleteProfile) {
        return '/home';
      }
      if (authState.isAdmin && _isStudentRoute(location)) {
        return '/admin';
      }
      if (!authState.isAdmin && _isAdminRoute(location)) {
        return '/home';
      }
      return null;
    }

    if (authState is AuthUnauthenticated || authState is AuthError) {
      if (kIsWeb && isOnboarding) {
        return '/';
      }
      if (_isProtectedRoute(location)) {
        if (kIsWeb) return '/login';
        final prefs = await SharedPreferences.getInstance();
        final onboardingDone =
            prefs.getBool(OnboardingScreen.onboardingCompletedKey) ?? false;
        return onboardingDone ? '/login' : '/onboarding';
      }
    }

    return null;
  }

  bool _isProtectedRoute(String location) {
    return location.startsWith('/home') ||
        location.startsWith('/lessons') ||
        location.startsWith('/calendar') ||
        location.startsWith('/scores') ||
        location.startsWith('/profile') ||
        location.startsWith('/complete-profile') ||
        location.startsWith('/lesson') ||
        location.startsWith('/quiz') ||
        location.startsWith('/admin');
  }

  bool _isStudentRoute(String location) {
    return location.startsWith('/home') ||
        location.startsWith('/lessons') ||
        location.startsWith('/calendar') ||
        location.startsWith('/scores') ||
        location.startsWith('/profile') ||
        location.startsWith('/lesson') ||
        location.startsWith('/quiz');
  }

  bool _isAdminRoute(String location) => location.startsWith('/admin');
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter() {
  final authCubit = getIt<AuthCubit>();
  return AppRouter(authCubit: authCubit).router;
}
