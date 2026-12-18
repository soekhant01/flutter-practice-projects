import 'package:assisitive_touch_demo_app/app.dart';
import 'package:assisitive_touch_demo_app/assistive_touch/assistive_touch_scope.dart';
import 'package:assisitive_touch_demo_app/assistive_touch/assistive_touch_storage.dart';
import 'package:assisitive_touch_demo_app/screens/inventory_screen.dart';
import 'package:assisitive_touch_demo_app/widgets/stockm_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';


// Test viewport: 400x800 logical, no safe-area insets, 80px bottom nav.
// => minX 8, maxX 336, minY 8, maxY 656 (usable height 648).
const _minX = 8.0;
const _minY = 8.0;
const _usableHeight = 648.0;

Future<SharedPreferences> _pumpApp(
  WidgetTester tester, {
  Map<String, Object> initial = const {},
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(StockMApp(prefs: prefs));
  await tester.pumpAndSettle();
  return prefs;
}

Finder get _button => find.byKey(AssistiveTouchScope.buttonKey);

void main() {
  testWidgets('button is present, and unique, on all five screens',
      (tester) async {
    await _pumpApp(tester);
    expect(_button, findsOneWidget);

    for (final label in const [
      'Sales',
      'Purchase',
      'Inventory',
      'Notifications',
      'Overview',
    ]) {
      await tester.tap(find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ));
      await tester.pumpAndSettle();
      expect(_button, findsOneWidget, reason: 'missing on $label');
    }
  });

  testWidgets('drag snaps to nearest edge, persists, survives navigation',
      (tester) async {
    final prefs = await _pumpApp(tester);

    await tester.drag(_button, const Offset(-300, -100));
    await tester.pumpAndSettle();

    final topLeft = tester.getTopLeft(_button);
    expect(topLeft.dx, _minX); // snapped to the left edge
    expect(prefs.getBool(AssistiveTouchStorage.isLeftKey), isTrue);
    expect(
      prefs.getDouble(AssistiveTouchStorage.verticalKey),
      closeTo((topLeft.dy - _minY) / _usableHeight, 0.01),
    );

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Sales'),
    ));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_button), topLeft);
  });

  testWidgets('restores saved position on start', (tester) async {
    await _pumpApp(tester, initial: {
      AssistiveTouchStorage.isLeftKey: true,
      AssistiveTouchStorage.verticalKey: 0.0,
    });
    expect(tester.getTopLeft(_button), const Offset(_minX, _minY));
  });

  testWidgets('drawer hides the button, navigates, and restores the button',
      (tester) async {
    await _pumpApp(tester);

    double opacity() => tester
        .widget<AnimatedOpacity>(find.byKey(AssistiveTouchScope.visibilityKey))
        .opacity;

    expect(find.byType(StockMDrawer), findsNothing);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.byType(StockMDrawer), findsOneWidget);
    expect(opacity(), 0);

    await tester.tap(find.descendant(
      of: find.byType(StockMDrawer),
      matching: find.text('Inventory'),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(StockMDrawer), findsNothing);
    expect(find.byType(InventoryScreen), findsOneWidget);
    expect(opacity(), 1);
    expect(_button, findsOneWidget);
  });

  testWidgets('tapping the scrim closes the drawer', (tester) async {
    await _pumpApp(tester);
    await tester.tap(_button);
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(390, 300)); // right of the 320px drawer
    await tester.pumpAndSettle();

    expect(find.byType(StockMDrawer), findsNothing);
  });
}
