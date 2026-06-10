import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/placeholder_screen.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: navigationShell.goBranch,
            extended: MediaQuery.sizeOf(context).width >= 800,
            labelType: NavigationRailLabelType.all,
            destinations: [
              NavigationRailDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard),
                label: Text(l10n.adminDashboard),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.waves_outlined),
                selectedIcon: const Icon(Icons.waves),
                label: Text(l10n.waves),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.stacked_bar_chart_outlined),
                selectedIcon: const Icon(Icons.stacked_bar_chart),
                label: Text(l10n.levels),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.people_outline),
                selectedIcon: const Icon(Icons.people),
                label: Text(l10n.users),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.mail_outline),
                selectedIcon: const Icon(Icons.mail),
                label: Text(l10n.invitations),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.grade_outlined),
                selectedIcon: const Icon(Icons.grade),
                label: Text(l10n.grades),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.assessment_outlined),
                selectedIcon: const Icon(Icons.assessment),
                label: Text(l10n.reports),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.fact_check_outlined),
                selectedIcon: const Icon(Icons.fact_check),
                label: Text(l10n.attendance),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: navigationShell),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
              onPressed: () => context.push('/admin/scan-qr'),
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(l10n.scanQr),
            ),
    );
  }
}

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).adminDashboard,
      icon: Icons.dashboard_outlined,
    );
  }
}

class AdminWavesScreen extends StatelessWidget {
  const AdminWavesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).waves,
      icon: Icons.waves_outlined,
    );
  }
}

class AdminLevelsScreen extends StatelessWidget {
  const AdminLevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).levels,
      icon: Icons.stacked_bar_chart_outlined,
    );
  }
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).users,
      icon: Icons.people_outline,
    );
  }
}

class AdminInvitationsScreen extends StatelessWidget {
  const AdminInvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).invitations,
      icon: Icons.mail_outline,
    );
  }
}

class AdminGradesScreen extends StatelessWidget {
  const AdminGradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).grades,
      icon: Icons.grade_outlined,
    );
  }
}

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).reports,
      icon: Icons.assessment_outlined,
    );
  }
}

class AdminAttendanceScreen extends StatelessWidget {
  const AdminAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: AppLocalizations.of(context).attendance,
      icon: Icons.fact_check_outlined,
    );
  }
}

class AdminScanQrScreen extends StatelessWidget {
  const AdminScanQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).scanQr)),
      body: PlaceholderScreen(
        title: AppLocalizations.of(context).scanQr,
        icon: Icons.qr_code_scanner,
      ),
    );
  }
}
