import 'package:flutter/material.dart';
import 'breakpoints.dart';
import 'slot_layout.dart';

/// A low-level layout widget that places named slots based on screen size.
///
/// More flexible than [AdaptiveScaffoldPlus] — use when you need full
/// control over layout structure.
///
/// Slots:
/// - [primaryNavigation] — side navigation (rail or drawer)
/// - [secondaryNavigation] — secondary panel (optional)
/// - [topNavigation] — top app bar slot
/// - [bottomNavigation] — bottom navigation bar
/// - [body] — main content area
/// - [secondaryBody] — secondary content (e.g. detail panel on large screens)
///
/// ```dart
/// AdaptiveLayout(
///   body: SlotLayout(
///     config: {
///       ScreenSize.small: SlotLayoutConfig.from(child: MobilePage()),
///       ScreenSize.large: SlotLayoutConfig.from(child: DesktopPage()),
///     },
///   ),
///   primaryNavigation: SlotLayout(
///     config: {
///       ScreenSize.medium: SlotLayoutConfig.from(child: MyNavRail()),
///       ScreenSize.large: SlotLayoutConfig.from(child: MyDrawer()),
///     },
///   ),
/// )
/// ```
class AdaptiveLayout extends StatelessWidget {
  /// Main content body.
  final SlotLayout? body;

  /// Secondary content (shown beside body on large screens).
  final SlotLayout? secondaryBody;

  /// Primary navigation slot (rail or drawer, shown on medium/large).
  final SlotLayout? primaryNavigation;

  /// Secondary navigation slot (optional).
  final SlotLayout? secondaryNavigation;

  /// Top navigation / app bar slot.
  final SlotLayout? topNavigation;

  /// Bottom navigation slot (shown on small screens).
  final SlotLayout? bottomNavigation;

  /// Custom breakpoints. Defaults to [AdaptiveBreakpoints].
  final AdaptiveBreakpoints? breakpoints;

  /// Background color of the layout.
  final Color? backgroundColor;

  const AdaptiveLayout({
    super.key,
    this.body,
    this.secondaryBody,
    this.primaryNavigation,
    this.secondaryNavigation,
    this.topNavigation,
    this.bottomNavigation,
    this.breakpoints,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bp = breakpoints ?? const AdaptiveBreakpoints();
    final size = bp.of(context);
    final isLarge = size == ScreenSize.large;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: topNavigation != null
          ? PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: topNavigation!,
            )
          : null,
      bottomNavigationBar:
          bottomNavigation != null ? bottomNavigation! : null,
      body: Row(
        children: [
          if (primaryNavigation != null) primaryNavigation!,
          if (secondaryNavigation != null) secondaryNavigation!,
          Expanded(
            child: Row(
              children: [
                if (body != null)
                  Expanded(
                    flex: isLarge && secondaryBody != null ? 1 : 1,
                    child: body!,
                  ),
                if (isLarge && secondaryBody != null)
                  Expanded(
                    child: secondaryBody!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
