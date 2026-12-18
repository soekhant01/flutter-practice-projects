import 'package:assisitive_touch_demo_app/app.dart';
import 'package:assisitive_touch_demo_app/assistive_touch/assistive_touch_scope.dart';
import 'package:assisitive_touch_demo_app/screens/inventory_screen.dart';
import 'package:assisitive_touch_demo_app/screens/notifications_screen.dart';
import 'package:assisitive_touch_demo_app/screens/purchase_screen.dart';
import 'package:assisitive_touch_demo_app/screens/sales_screen.dart';
import 'package:assisitive_touch_demo_app/widgets/stockm_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';


Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(StockMApp(prefs: prefs));
  await tester.pumpAndSettle();
}

Finder get _button => find.byKey(AssistiveTouchScope.buttonKey);
Finder _action(int i) => find.byKey(AssistiveTouchScope.quickActionKey(i));

void main() {
  testWidgets('long press shows exactly four circles (no Inventory)',
          (tester) async {
        await _pumpApp(tester);
        expect(_action(0), findsNothing);

        await tester.longPress(_button);
        await tester.pumpAndSettle();

        for (var i = 0; i < 4; i++) {
          expect(_action(i), findsOneWidget);
        }
        expect(_action(4), findsNothing);
        expect(find.byType(StockMDrawer), findsNothing);
      });

  testWidgets('tapping each circle navigates and closes the menu',
          (tester) async {
        await _pumpApp(tester);

        final targets = <int, Type>{
          1: SalesScreen,
          2: PurchaseScreen,
          3: NotificationsScreen,
        };
        for (final entry in targets.entries) {
          await tester.longPress(_button);
          await tester.pumpAndSettle();
          await tester.tap(_action(entry.key));
          await tester.pumpAndSettle();

          expect(find.byType(entry.value), findsOneWidget);
          expect(_action(0), findsNothing, reason: 'menu closed');
          expect(_button, findsOneWidget, reason: 'button still there');
        }
      });

  testWidgets('tapping outside the circles closes the menu', (tester) async {
    await _pumpApp(tester);
    await tester.longPress(_button);
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(20, 120));
    await tester.pumpAndSettle();

    expect(_action(0), findsNothing);
  });

  testWidgets('a normal tap still opens the drawer', (tester) async {
    await _pumpApp(tester);
    await tester.tap(_button);
    await tester.pumpAndSettle();

    expect(find.byType(StockMDrawer), findsOneWidget);
    expect(_action(0), findsNothing);

    await tester.tap(find.descendant(
      of: find.byType(StockMDrawer),
      matching: find.text('Inventory'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(InventoryScreen), findsOneWidget);
  });
}
