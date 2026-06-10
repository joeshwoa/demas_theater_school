import 'package:demas_school/core/responsive/breakpoints.dart';
import 'package:demas_school/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Centered, width-constrained form layout for admin create/edit screens.
class AdminFormLayout extends StatelessWidget {
  const AdminFormLayout({
    super.key,
    required this.children,
    this.maxWidth = 720,
  });

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Breakpoints.isMobileContext(context)
        ? AppColors.spacingLg
        : AppColors.spacingXl;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: AppColors.spacingLg,
          ),
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppColors.spacingMd),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Switch row that keeps label and control together in RTL layouts.
class AdminSwitchField extends StatelessWidget {
  const AdminSwitchField({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppColors.spacingMd,
        vertical: AppColors.spacingSm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppColors.spacingMd),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
