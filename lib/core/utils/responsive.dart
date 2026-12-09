import 'package:flutter/widgets.dart';

class Breakpoints {
  Breakpoints._();

  static const double mobile = 720;
  static const double tablet = 1024;
  static const double wide = 1280;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isMobile => screenWidth < Breakpoints.mobile;

  bool get isTablet =>
      screenWidth >= Breakpoints.mobile && screenWidth < Breakpoints.tablet;

  bool get isDesktop => screenWidth >= Breakpoints.tablet;

  int get propertyColumns {
    if (isMobile) return 1;
    if (isTablet) return 2;
    if (screenWidth >= 1500) return 3;
    return 3;
  }
}
