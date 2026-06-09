import 'package:flutter/material.dart';
import 'breakpoints.dart';

/// Configuration for a single slot at a specific [ScreenSize].
class SlotLayoutConfig {
  /// The widget to display at this breakpoint.
  final Widget Function(BuildContext context) builder;

  /// Entrance animation. Defaults to [FadeTransition].
  final Widget Function(Widget child, Animation<double> animation)?
      inAnimation;

  /// Exit animation. Defaults to [FadeTransition].
  final Widget Function(Widget child, Animation<double> animation)?
      outAnimation;

  const SlotLayoutConfig({
    required this.builder,
    this.inAnimation,
    this.outAnimation,
  });

  /// Creates a [SlotLayoutConfig] with a static widget.
  factory SlotLayoutConfig.from({
    required Widget child,
    Widget Function(Widget, Animation<double>)? inAnimation,
    Widget Function(Widget, Animation<double>)? outAnimation,
  }) =>
      SlotLayoutConfig(
        builder: (_) => child,
        inAnimation: inAnimation,
        outAnimation: outAnimation,
      );
}

/// A widget that renders different children based on the current [ScreenSize].
///
/// Use inside [AdaptiveLayout] slots to define breakpoint-specific widgets.
///
/// ```dart
/// SlotLayout(
///   config: {
///     ScreenSize.small: SlotLayoutConfig.from(child: MobileNav()),
///     ScreenSize.medium: SlotLayoutConfig.from(child: TabletNav()),
///     ScreenSize.large: SlotLayoutConfig.from(child: DesktopNav()),
///   },
/// )
/// ```
class SlotLayout extends StatefulWidget {
  /// Maps each [ScreenSize] to a [SlotLayoutConfig].
  final Map<ScreenSize, SlotLayoutConfig> config;

  /// Custom breakpoints. If null, uses [AdaptiveBreakpoints] defaults.
  final AdaptiveBreakpoints? breakpoints;

  const SlotLayout({
    super.key,
    required this.config,
    this.breakpoints,
  });

  @override
  State<SlotLayout> createState() => _SlotLayoutState();
}

class _SlotLayoutState extends State<SlotLayout>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  ScreenSize? _currentSize;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bp = widget.breakpoints ?? const AdaptiveBreakpoints();
    final newSize = bp.of(context);
    if (newSize != _currentSize) {
      _currentSize = newSize;
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bp = widget.breakpoints ?? const AdaptiveBreakpoints();
    final size = bp.of(context);

    // Fallback: small → medium → large
    final config = widget.config[size] ??
        widget.config[ScreenSize.medium] ??
        widget.config[ScreenSize.small];

    if (config == null) return const SizedBox.shrink();

    final child = config.builder(context);

    if (config.inAnimation != null) {
      return config.inAnimation!(child, _animation);
    }

    return FadeTransition(opacity: _animation, child: child);
  }
}
