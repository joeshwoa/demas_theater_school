import 'package:demas_school/core/di/injection.dart';
import 'package:demas_school/core/responsive/breakpoints.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:demas_school/shared/models/enums.dart';
import 'package:demas_school/shared/repositories/profile_repository.dart';
import 'package:demas_school/shared/repositories/report_repository.dart';
import 'package:demas_school/shared/repositories/wave_repository.dart';
import 'package:demas_school/shared/widgets/admin_stat_card.dart';
import 'package:demas_school/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;
  String? _error;
  int _totalUsers = 0;
  int _totalWaves = 0;
  int _activeWaves = 0;
  double _avgScore = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profiles = await getIt<ProfileRepository>().getAllStudents();
      final waves = await getIt<WaveRepository>().getAll();
      final active = waves.where((w) => w.status == WaveStatus.active).length;
      var avg = 0.0;
      if (waves.isNotEmpty) {
        final stats =
            await getIt<ReportRepository>().getWaveStats(waves.first.id);
        avg = (stats['average_score'] as num?)?.toDouble() ?? 0;
      }
      setState(() {
        _totalUsers = profiles.length;
        _totalWaves = waves.length;
        _activeWaves = active;
        _avgScore = avg;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final columns = Breakpoints.value(
      context: context,
      mobile: 2,
      tablet: 2,
      desktop: 4,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AsyncStateView(
        isLoading: _loading,
        error: _error,
        isEmpty: false,
        onRetry: _loadStats,
        child: RefreshIndicator(
          onRefresh: _loadStats,
          child: ListView(
            padding: const EdgeInsets.all(AppColors.spacingLg),
            children: [
              Text(
                l10n.adminDashboard,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppColors.spacingLg),
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppColors.spacingMd,
                mainAxisSpacing: AppColors.spacingMd,
                childAspectRatio:
                    Breakpoints.isMobileContext(context) ? 1.05 : 1.15,
                children: [
                  AdminStatCard(
                    title: l10n.users,
                    value: '$_totalUsers',
                    icon: Icons.people,
                  ),
                  AdminStatCard(
                    title: l10n.waves,
                    value: '$_totalWaves',
                    subtitle: '$_activeWaves ${l10n.active}',
                    icon: Icons.waves,
                  ),
                  AdminStatCard(
                    title: l10n.overallScore,
                    value: _avgScore.toStringAsFixed(1),
                    icon: Icons.leaderboard,
                  ),
                  AdminStatCard(
                    title: l10n.attendance,
                    value: '—',
                    icon: Icons.qr_code_scanner,
                    color: AppColors.info,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
