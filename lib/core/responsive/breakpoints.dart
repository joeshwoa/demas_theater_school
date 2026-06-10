import 'package:flutter/material.dart';

abstract final class Breakpoints {
  static const mobile = 600.0;
  static const tablet = 1024.0;

  static bool isMobile(double width) => width < mobile;
  static bool isTablet(double width) => width >= mobile && width < tablet;
  static bool isDesktop(double width) => width >= tablet;

  static bool isMobileContext(BuildContext context) =>
      isMobile(MediaQuery.sizeOf(context).width);

  static bool isTabletContext(BuildContext context) =>
      isTablet(MediaQuery.sizeOf(context).width);

  static bool isDesktopContext(BuildContext context) =>
      isDesktop(MediaQuery.sizeOf(context).width);

  static T value<T>({
    required BuildContext context,
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (isDesktop(width)) return desktop;
    if (isTablet(width)) return tablet;
    return mobile;
  }
}
