import 'package:flutter/material.dart';

/// Defines a navigation destination used by [AdaptiveScaffoldPlus].
///
/// Each destination maps to a tab in:
/// - [BottomNavigationBar] on small screens
/// - [NavigationRail] on medium screens
/// - [NavigationDrawer] on large screens
///
/// Example:
/// ```dart
/// AdaptiveDestination(
///   icon: Icons.home_outlined,
///   selectedIcon: Icons.home,
///   label: 'Home',
/// )
/// ```
class AdaptiveDestination {
  /// Icon shown when this destination is not selected.
  final IconData icon;

  /// Icon shown when this destination is selected.
  /// Falls back to [icon] if not provided.
  final IconData? selectedIcon;

  /// Label shown below the icon or beside it.
  final String label;

  /// Optional tooltip shown on long press / hover.
  final String? tooltip;

  /// Optional badge widget (e.g. notification count).
  final Widget? badge;

  const AdaptiveDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.tooltip,
    this.badge,
  });

  /// Converts to [BottomNavigationBarItem].
  BottomNavigationBarItem toBottomNavItem() {
    Widget iconWidget = Icon(icon);
    Widget activeIconWidget = Icon(selectedIcon ?? icon);

    if (badge != null) {
      iconWidget = Badge(label: badge, child: iconWidget);
      activeIconWidget = Badge(label: badge, child: activeIconWidget);
    }

    return BottomNavigationBarItem(
      icon: iconWidget,
      activeIcon: activeIconWidget,
      label: label,
      tooltip: tooltip,
    );
  }

  /// Converts to [NavigationRailDestination].
  NavigationRailDestination toRailDestination() {
    Widget iconWidget = Icon(icon);
    Widget activeIconWidget = Icon(selectedIcon ?? icon);

    if (badge != null) {
      iconWidget = Badge(label: badge, child: iconWidget);
      activeIconWidget = Badge(label: badge, child: activeIconWidget);
    }

    return NavigationRailDestination(
      icon: iconWidget,
      selectedIcon: activeIconWidget,
      label: Text(label),
    );
  }

  /// Converts to [NavigationDrawerDestination].
  NavigationDrawerDestination toDrawerDestination() {
    Widget iconWidget = Icon(icon);

    if (badge != null) {
      iconWidget = Badge(label: badge, child: iconWidget);
    }

    return NavigationDrawerDestination(
      icon: iconWidget,
      selectedIcon: Icon(selectedIcon ?? icon),
      label: Text(label),
    );
  }
}
