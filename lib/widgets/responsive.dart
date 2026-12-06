import 'package:flutter/material.dart';

/// Shared responsive layout breakpoints and helpers for iPhone and iPad.
class Responsive {
  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= 600;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 720;

  static int gridColumns(
    BuildContext context, {
    int phone = 2,
    int tabletPortrait = 3,
    int tabletLandscape = 4,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 960) return tabletLandscape;
    if (width >= 600) return tabletPortrait;
    return phone;
  }

  static double productMainAxisExtent(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 600) return 275;
    return 255;
  }

  static double horizontalPadding(BuildContext context) =>
      isTablet(context) ? 28.0 : 16.0;
}

/// Centers [child] within [maxWidth] on tablets/iPads while keeping full width on phones.
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  const ResponsiveBody({
    super.key,
    required this.child,
    this.maxWidth = 680,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
