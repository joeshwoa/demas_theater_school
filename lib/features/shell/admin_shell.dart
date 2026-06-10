import 'package:demas_school/core/responsive/breakpoints.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    _AdminDestination(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, labelKey: _LabelKey.dashboard),
    _AdminDestination(icon: Icons.waves_outlined, selectedIcon: Icons.waves, labelKey: _LabelKey.waves),
    _AdminDestination(icon: Icons.stacked_bar_chart_outlined, selectedIcon: Icons.stacked_bar_chart, labelKey: _LabelKey.levels),
    _AdminDestination(icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book, labelKey: _LabelKey.lessons),
    _AdminDestination(icon: Icons.people_outline, selectedIcon: Icons.people, labelKey: _LabelKey.users),
    _AdminDestination(icon: Icons.pending_actions_outlined, selectedIcon: Icons.pending_actions, labelKey: _LabelKey.pendingUsers),
    _AdminDestination(icon: Icons.mail_outline, selectedIcon: Icons.mail, labelKey: _LabelKey.invitations),
    _AdminDestination(icon: Icons.qr_code_scanner_outlined, selectedIcon: Icons.qr_code_scanner, labelKey: _LabelKey.attendance),
    _AdminDestination(icon: Icons.grade_outlined, selectedIcon: Icons.grade, labelKey: _LabelKey.grades),
    _AdminDestination(icon: Icons.analytics_outlined, selectedIcon: Icons.analytics, labelKey: _LabelKey.reports),
    _AdminDestination(icon: Icons.campaign_outlined, selectedIcon: Icons.campaign, labelKey: _LabelKey.announcements),
  ];

  String _label(AppLocalizations l10n, _LabelKey key) => switch (key) {
        _LabelKey.dashboard => l10n.adminDashboard,
        _LabelKey.waves => l10n.waves,
        _LabelKey.levels => l10n.levels,
        _LabelKey.lessons => l10n.lessons,
        _LabelKey.users => l10n.users,
        _LabelKey.pendingUsers => l10n.pendingUsers,
        _LabelKey.invitations => l10n.invitations,
        _LabelKey.attendance => l10n.attendance,
        _LabelKey.grades => l10n.grades,
        _LabelKey.reports => l10n.reports,
        _LabelKey.announcements => l10n.announcements,
      };

  void _onTap(int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMobile = Breakpoints.isMobileContext(context);

    if (isMobile) {
      return Scaffold(
        body: navigationShell,
        drawer: Drawer(
          child: _SideNav(
            destinations: _destinations,
            currentIndex: navigationShell.currentIndex,
            labelBuilder: (key) => _label(l10n, key),
            onTap: _onTap,
          ),
        ),
        appBar: AppBar(
          title: Text(_label(l10n, _destinations[navigationShell.currentIndex].labelKey)),
          backgroundColor: AppColors.mintGreenLight,
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          SizedBox(
            width: Breakpoints.isDesktopContext(context) ? 260 : 220,
            child: Material(
              color: AppColors.surfaceWhite,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppColors.spacingLg),
                    color: AppColors.mintGreenLight,
                    child: Text(
                      l10n.appTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: _SideNav(
                      destinations: _destinations,
                      currentIndex: navigationShell.currentIndex,
                      labelBuilder: (key) => _label(l10n, key),
                      onTap: _onTap,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.destinations,
    required this.currentIndex,
    required this.labelBuilder,
    required this.onTap,
  });

  final List<_AdminDestination> destinations;
  final int currentIndex;
  final String Function(_LabelKey key) labelBuilder;
  final void Function(int index) onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppColors.spacingSm),
      itemCount: destinations.length,
      itemBuilder: (context, index) {
        final destination = destinations[index];
        final selected = index == currentIndex;
        return ListTile(
          leading: Icon(
            selected ? destination.selectedIcon : destination.icon,
            color: selected ? AppColors.accentGreen : AppColors.textSecondary,
          ),
          title: Text(
            labelBuilder(destination.labelKey),
            style: TextStyle(
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              color: selected ? AppColors.accentGreen : AppColors.textPrimary,
            ),
          ),
          selected: selected,
          selectedTileColor: AppColors.mintGreenLight,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusSm)),
          onTap: () => onTap(index),
        );
      },
    );
  }
}

enum _LabelKey { dashboard, waves, levels, lessons, users, pendingUsers, invitations, attendance, grades, reports, announcements }

class _AdminDestination {
  const _AdminDestination({
    required this.icon,
    required this.selectedIcon,
    required this.labelKey,
  });

  final IconData icon;
  final IconData selectedIcon;
  final _LabelKey labelKey;
}
