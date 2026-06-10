import 'package:flutter/material.dart';

import 'breakpoints.dart';

enum DeviceType { mobile, tablet, desktop }

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.maxContentWidth = 1200,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final double maxContentWidth;

  static DeviceType deviceTypeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (Breakpoints.isDesktop(width)) return DeviceType.desktop;
    if (Breakpoints.isTablet(width)) return DeviceType.tablet;
    return DeviceType.mobile;
  }

  static double horizontalPadding(BuildContext context) {
    return switch (deviceTypeOf(context)) {
      DeviceType.mobile => 20,
      DeviceType.tablet => 32,
      DeviceType.desktop => 48,
    };
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        late final Widget child;
        if (Breakpoints.isDesktop(width)) {
          child = desktop ?? tablet ?? mobile;
        } else if (Breakpoints.isTablet(width)) {
          child = tablet ?? mobile;
        } else {
          child = mobile;
        }

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: child,
          ),
        );
      },
    );
  }
}
