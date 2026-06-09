import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_scaffold_plus/adaptive_scaffold_plus.dart';

const List<AdaptiveDestination> _destinations = [
  AdaptiveDestination(icon: Icons.home, label: 'Home'),
  AdaptiveDestination(icon: Icons.search, label: 'Search'),
  AdaptiveDestination(icon: Icons.person, label: 'Profile'),
];

Widget _buildApp({double width = 400}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: Size(width, 800)),
      child: AdaptiveScaffoldPlus(
        destinations: _destinations,
        body: (index) => Text('Page $index'),
      ),
    ),
  );
}

void main() {
  group('AdaptiveScaffoldPlus', () {
    testWidgets('shows NavigationBar on small screen', (tester) async {
      await tester.pumpWidget(_buildApp(width: 400));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('shows NavigationRail on medium screen', (tester) async {
      await tester.pumpWidget(_buildApp(width: 800));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('shows NavigationDrawer area on large screen', (tester) async {
      await tester.pumpWidget(_buildApp(width: 1300));
      expect(find.byType(NavigationDrawer), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('tapping destination changes page', (tester) async {
      await tester.pumpWidget(_buildApp(width: 400));
      expect(find.text('Page 0'), findsOneWidget);
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
    });

    testWidgets('onDestinationSelected callback fires', (tester) async {
      int selected = -1;
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: AdaptiveScaffoldPlus(
            destinations: _destinations,
            body: (index) => Text('Page $index'),
            onDestinationSelected: (i) => selected = i,
          ),
        ),
      ));
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(selected, 1);
    });

    testWidgets('custom breakpoints work', (tester) async {
      // With small breakpoint at 700, a 650px screen should show bottom nav
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(650, 800)),
          child: AdaptiveScaffoldPlus(
            breakpoints: const AdaptiveBreakpoints(small: 700, large: 1200),
            destinations: _destinations,
            body: (index) => Text('Page $index'),
          ),
        ),
      ));
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });

  group('Breakpoints', () {
    testWidgets('isSmall returns true under 600', (tester) async {
      late bool result;
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(400, 800)),
          child: Builder(builder: (ctx) {
            result = Breakpoints.isSmall(ctx);
            return const SizedBox();
          }),
        ),
      ));
      expect(result, true);
    });

    testWidgets('isLarge returns true over 1200', (tester) async {
      late bool result;
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(1400, 800)),
          child: Builder(builder: (ctx) {
            result = Breakpoints.isLarge(ctx);
            return const SizedBox();
          }),
        ),
      ));
      expect(result, true);
    });
  });
}
