import 'package:demas_school/core/responsive/breakpoints.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:demas_school/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WebLandingScreen extends StatelessWidget {
  const WebLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDesktop = Breakpoints.isDesktopContext(context);
    final maxWidth = isDesktop ? 1200.0 : 960.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _LandingNavBar(l10n: l10n, maxWidth: maxWidth),
          ),
          SliverToBoxAdapter(
            child: _HeroSection(l10n: l10n, maxWidth: maxWidth),
          ),
          SliverToBoxAdapter(
            child: _StatsBar(l10n: l10n, maxWidth: maxWidth),
          ),
          SliverToBoxAdapter(
            child: _FeaturesSection(l10n: l10n, maxWidth: maxWidth),
          ),
          SliverToBoxAdapter(
            child: _HowItWorksSection(l10n: l10n, maxWidth: maxWidth),
          ),
          SliverToBoxAdapter(
            child: _CtaSection(l10n: l10n, maxWidth: maxWidth),
          ),
          SliverToBoxAdapter(
            child: _LandingFooter(l10n: l10n, maxWidth: maxWidth),
          ),
        ],
      ),
    );
  }
}

class _LandingNavBar extends StatelessWidget {
  const _LandingNavBar({required this.l10n, required this.maxWidth});

  final AppLocalizations l10n;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.92),
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppColors.spacingLg,
              vertical: AppColors.spacingMd,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.mintGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.theater_comedy_outlined,
                    color: AppColors.accentGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.appTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => context.go('/login'),
                  child: Text(l10n.logIn),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => context.go('/signup'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ctaBlack,
                    foregroundColor: AppColors.textOnDark,
                  ),
                  child: Text(l10n.signUp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.l10n, required this.maxWidth});

  final AppLocalizations l10n;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Breakpoints.isDesktopContext(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.mintGreenLight, AppColors.background],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppColors.spacingLg,
              vertical: isDesktop ? 96 : 56,
            ),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: _HeroCopy(l10n: l10n)),
                      const SizedBox(width: 48),
                      Expanded(child: _HeroVisual(l10n: l10n)),
                    ],
                  )
                : Column(
                    children: [
                      _HeroCopy(l10n: l10n),
                      const SizedBox(height: 40),
                      _HeroVisual(l10n: l10n),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.mintGreen,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            l10n.landingBadge,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.accentGreen,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.landingHeroTitle,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.15,
                color: AppColors.textPrimary,
              ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.landingHeroSubtitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: () => context.go('/signup'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ctaBlack,
                foregroundColor: AppColors.textOnDark,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              ),
              child: Text(l10n.getStarted),
            ),
            OutlinedButton(
              onPressed: () => context.go('/login'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              ),
              child: Text(l10n.logIn),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.ctaBlack.withValues(alpha: 0.06),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        children: [
          _PreviewRow(
            icon: Icons.menu_book_outlined,
            label: l10n.lessons,
            value: l10n.landingPreviewLessons,
          ),
          const Divider(height: 28),
          _PreviewRow(
            icon: Icons.qr_code_scanner_outlined,
            label: l10n.attendance,
            value: l10n.landingPreviewAttendance,
          ),
          const Divider(height: 28),
          _PreviewRow(
            icon: Icons.leaderboard_outlined,
            label: l10n.scores,
            value: l10n.landingPreviewScores,
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.mintGreenLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.accentGreen),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
        const Icon(Icons.check_circle, color: AppColors.accentGreen, size: 20),
      ],
    );
  }
}

class _StatsBar extends StatelessWidget {
  const _StatsBar({required this.l10n, required this.maxWidth});

  final AppLocalizations l10n;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final stats = [
      (l10n.landingStat1Value, l10n.landingStat1Label),
      (l10n.landingStat2Value, l10n.landingStat2Label),
      (l10n.landingStat3Value, l10n.landingStat3Label),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppColors.spacingLg),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: stats
                .map(
                  (s) => SizedBox(
                    width: Breakpoints.isMobileContext(context) ? double.infinity : 280,
                    child: _StatCard(value: s.$1, label: s.$2),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.accentGreen,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection({required this.l10n, required this.maxWidth});

  final AppLocalizations l10n;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final features = [
      (
        Icons.waves_outlined,
        l10n.landingFeature1Title,
        l10n.landingFeature1Body,
      ),
      (
        Icons.school_outlined,
        l10n.landingFeature2Title,
        l10n.landingFeature2Body,
      ),
      (
        Icons.analytics_outlined,
        l10n.landingFeature3Title,
        l10n.landingFeature3Body,
      ),
      (
        Icons.campaign_outlined,
        l10n.landingFeature4Title,
        l10n.landingFeature4Body,
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppColors.spacingLg,
            vertical: 48,
          ),
          child: Column(
            children: [
              Text(
                l10n.landingFeatures,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.landingFeaturesSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 32),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossCount = constraints.maxWidth > 900 ? 2 : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossCount,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: crossCount == 2 ? 2.2 : 1.6,
                    ),
                    itemCount: features.length,
                    itemBuilder: (context, index) {
                      final f = features[index];
                      return _FeatureCard(
                        icon: f.$1,
                        title: f.$2,
                        body: f.$3,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.mintGreenLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.accentGreen),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksSection extends StatelessWidget {
  const _HowItWorksSection({required this.l10n, required this.maxWidth});

  final AppLocalizations l10n;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final steps = [
      l10n.landingStep1,
      l10n.landingStep2,
      l10n.landingStep3,
      l10n.landingStep4,
    ];

    return Container(
      width: double.infinity,
      color: AppColors.mintGreenLight,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppColors.spacingLg,
              vertical: 56,
            ),
            child: Column(
              children: [
                Text(
                  l10n.landingHowItWorks,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 32),
                ...steps.asMap().entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _StepTile(number: e.key + 1, text: e.value),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.ctaBlack,
            foregroundColor: AppColors.textOnDark,
            child: Text('$number'),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CtaSection extends StatelessWidget {
  const _CtaSection({required this.l10n, required this.maxWidth});

  final AppLocalizations l10n;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppColors.spacingLg),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            decoration: BoxDecoration(
              color: AppColors.ctaBlack,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  l10n.landingCtaTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.textOnDark,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.landingCtaSubtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textOnDark.withValues(alpha: 0.75),
                      ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => context.go('/signup'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentGreen,
                    foregroundColor: AppColors.textOnDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 18,
                    ),
                  ),
                  child: Text(l10n.getStarted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LandingFooter extends StatelessWidget {
  const _LandingFooter({required this.l10n, required this.maxWidth});

  final AppLocalizations l10n;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.all(AppColors.spacingLg),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '© ${DateTime.now().year} ${l10n.appTitle}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(l10n.logIn),
                ),
                TextButton(
                  onPressed: () => context.go('/signup'),
                  child: Text(l10n.signUp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
