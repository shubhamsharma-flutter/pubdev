import 'package:flutter/material.dart';

/// Defines the breakpoints used to determine the current screen size category.
///
/// You can use the default Material 3 breakpoints or define your own.
///
/// ```dart
/// // Default usage
/// Breakpoints.small  // < 600px
/// Breakpoints.medium // 600px - 1200px
/// Breakpoints.large  // > 1200px
///
/// // Custom breakpoints
/// final myBreakpoints = AdaptiveBreakpoints(
///   small: 500,
///   large: 1100,
/// );
/// ```
class Breakpoints {
  /// Width below which the layout is considered "small" (mobile).
  /// Default: 600
  static const double small = 600;

  /// Width above which the layout is considered "large" (desktop).
  /// Default: 1200
  static const double large = 1200;

  /// Returns true if the current screen is small (mobile).
  static bool isSmall(BuildContext context) =>
      MediaQuery.sizeOf(context).width < small;

  /// Returns true if the current screen is medium (tablet).
  static bool isMedium(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= small && width < large;
  }

  /// Returns true if the current screen is large (desktop).
  static bool isLarge(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= large;

  /// Returns the current [ScreenSize] enum value.
  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < small) return ScreenSize.small;
    if (width < large) return ScreenSize.medium;
    return ScreenSize.large;
  }
}

/// Custom breakpoints for your app.
///
/// Pass to [AdaptiveScaffoldPlus] via the [breakpoints] parameter.
class AdaptiveBreakpoints {
  /// Width below which layout is "small". Default: 600.
  final double small;

  /// Width above which layout is "large". Default: 1200.
  final double large;

  const AdaptiveBreakpoints({
    this.small = 600,
    this.large = 1200,
  });

  /// Returns the current [ScreenSize] for the given context.
  ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < small) return ScreenSize.small;
    if (width < large) return ScreenSize.medium;
    return ScreenSize.large;
  }
}

/// Represents the current screen size category.
enum ScreenSize {
  /// Mobile phones (width < 600px by default).
  small,

  /// Tablets (width 600px–1200px by default).
  medium,

  /// Desktops / large screens (width > 1200px by default).
  large,
}
