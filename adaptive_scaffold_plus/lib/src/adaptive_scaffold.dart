import 'package:flutter/material.dart';
import 'adaptive_destination.dart';
import 'breakpoints.dart';

/// A high-level scaffold that automatically adapts its navigation pattern
/// based on screen size, following Material 3 guidelines.
///
/// ## Navigation adapts automatically:
/// | Screen Size  | Width         | Navigation Type         |
/// |--------------|---------------|-------------------------|
/// | Small        | < 600px       | BottomNavigationBar     |
/// | Medium       | 600 – 1200px  | NavigationRail (side)   |
/// | Large        | > 1200px      | NavigationDrawer (full) |
///
/// ## Basic usage:
/// ```dart
/// AdaptiveScaffoldPlus(
///   destinations: const [
///     AdaptiveDestination(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
///     AdaptiveDestination(icon: Icons.search_outlined, selectedIcon: Icons.search, label: 'Search'),
///     AdaptiveDestination(icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Profile'),
///   ],
///   body: (index) => pages[index],
/// )
/// ```
///
/// ## With custom breakpoints:
/// ```dart
/// AdaptiveScaffoldPlus(
///   breakpoints: AdaptiveBreakpoints(small: 500, large: 1100),
///   destinations: [...],
///   body: (index) => pages[index],
/// )
/// ```
///
/// ## With second body panel (list-detail pattern):
/// ```dart
/// AdaptiveScaffoldPlus(
///   destinations: [...],
///   body: (index) => MyListView(),
///   secondaryBody: (index) => MyDetailView(),
/// )
/// ```
class AdaptiveScaffoldPlus extends StatefulWidget {
  /// Navigation destinations shown in the nav bar / rail / drawer.
  final List<AdaptiveDestination> destinations;

  /// Builder for the primary body content. Receives the current selected index.
  final Widget Function(int selectedIndex) body;

  /// Optional secondary body shown beside [body] on large screens (list-detail pattern).
  final Widget Function(int selectedIndex)? secondaryBody;

  /// App bar shown at the top. Optional.
  final PreferredSizeWidget? appBar;

  /// Floating action button. Optional.
  final Widget? floatingActionButton;

  /// FAB location. Defaults to [FloatingActionButtonLocation.endFloat].
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// Initial selected destination index. Defaults to 0.
  final int initialIndex;

  /// Called when the user taps a destination.
  final ValueChanged<int>? onDestinationSelected;

  /// Custom breakpoints. Defaults to Material 3 standard breakpoints.
  final AdaptiveBreakpoints breakpoints;

  /// Whether to show destination labels in [NavigationRail].
  /// Defaults to [NavigationRailLabelType.all].
  final NavigationRailLabelType railLabelType;

  /// Custom header widget shown above destinations in [NavigationRail] / drawer.
  final Widget? navigationHeader;

  /// Custom footer widget shown below destinations in [NavigationRail] / drawer.
  final Widget? navigationFooter;

  /// Extended label for the navigation rail on medium screens.
  /// When true, labels appear beside icons.
  final bool extendedRail;

  /// Whether to show a divider between navigation and body on medium/large.
  final bool showNavigationDivider;

  /// Background color for the navigation component.
  final Color? navigationBackgroundColor;

  /// Duration of layout transition animations.
  final Duration transitionDuration;

  /// Scaffold background color.
  final Color? backgroundColor;

  /// Whether the body should resize when keyboard appears.
  final bool? resizeToAvoidBottomInset;

  const AdaptiveScaffoldPlus({
    super.key,
    required this.destinations,
    required this.body,
    this.secondaryBody,
    this.appBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.initialIndex = 0,
    this.onDestinationSelected,
    this.breakpoints = const AdaptiveBreakpoints(),
    this.railLabelType = NavigationRailLabelType.all,
    this.navigationHeader,
    this.navigationFooter,
    this.extendedRail = false,
    this.showNavigationDivider = true,
    this.navigationBackgroundColor,
    this.transitionDuration = const Duration(milliseconds: 200),
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
  }) : assert(destinations.length >= 2, 'At least 2 destinations required.');

  @override
  State<AdaptiveScaffoldPlus> createState() => _AdaptiveScaffoldPlusState();
}

class _AdaptiveScaffoldPlusState extends State<AdaptiveScaffoldPlus> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onDestinationSelected(int index) {
    setState(() => _selectedIndex = index);
    widget.onDestinationSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.breakpoints.of(context);

    return switch (size) {
      ScreenSize.small => _buildSmall(context),
      ScreenSize.medium => _buildMedium(context),
      ScreenSize.large => _buildLarge(context),
    };
  }

  // ── Small: BottomNavigationBar ──────────────────────────────────────────

  Widget _buildSmall(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: widget.appBar,
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation: widget.floatingActionButtonLocation,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      body: AnimatedSwitcher(
        duration: widget.transitionDuration,
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: widget.body(_selectedIndex),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: widget.navigationBackgroundColor,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: widget.destinations
            .map((d) => NavigationDestination(
                  icon: d.badge != null
                      ? Badge(label: d.badge, child: Icon(d.icon))
                      : Icon(d.icon),
                  selectedIcon: d.badge != null
                      ? Badge(
                          label: d.badge,
                          child: Icon(d.selectedIcon ?? d.icon))
                      : Icon(d.selectedIcon ?? d.icon),
                  label: d.label,
                  tooltip: d.tooltip,
                ))
            .toList(),
      ),
    );
  }

  // ── Medium: NavigationRail ──────────────────────────────────────────────

  Widget _buildMedium(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: widget.appBar,
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation: widget.floatingActionButtonLocation,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: widget.navigationBackgroundColor,
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationSelected,
            labelType: widget.railLabelType,
            extended: widget.extendedRail,
            leading: widget.navigationHeader,
            trailing: widget.navigationFooter != null
                ? Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: widget.navigationFooter!,
                    ),
                  )
                : null,
            destinations: widget.destinations
                .map((d) => d.toRailDestination())
                .toList(),
          ),
          if (widget.showNavigationDivider) const VerticalDivider(width: 1),
          Expanded(
            child: AnimatedSwitcher(
              duration: widget.transitionDuration,
              child: KeyedSubtree(
                key: ValueKey(_selectedIndex),
                child: widget.body(_selectedIndex),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Large: NavigationDrawer ─────────────────────────────────────────────

  Widget _buildLarge(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: widget.appBar,
      floatingActionButton: widget.floatingActionButton,
      floatingActionButtonLocation: widget.floatingActionButtonLocation,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      body: Row(
        children: [
          // Permanent drawer
          Container(
            width: 256,
            color: widget.navigationBackgroundColor ??
                colorScheme.surfaceContainerLow,
            child: Column(
              children: [
                if (widget.navigationHeader != null)
                  widget.navigationHeader!,
                Expanded(
                  child: NavigationDrawer(
                    backgroundColor: Colors.transparent,
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _onDestinationSelected,
                    children: widget.destinations
                        .map((d) => d.toDrawerDestination())
                        .toList(),
                  ),
                ),
                if (widget.navigationFooter != null)
                  widget.navigationFooter!,
              ],
            ),
          ),
          if (widget.showNavigationDivider) const VerticalDivider(width: 1),
          // Body (with optional secondary body for list-detail)
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: widget.transitionDuration,
                    child: KeyedSubtree(
                      key: ValueKey(_selectedIndex),
                      child: widget.body(_selectedIndex),
                    ),
                  ),
                ),
                if (widget.secondaryBody != null) ...[
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: widget.transitionDuration,
                      child: KeyedSubtree(
                        key: ValueKey('secondary_$_selectedIndex'),
                        child: widget.secondaryBody!(_selectedIndex),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
