import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../screens/inventory_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/overview_screen.dart';
import '../screens/purchase_screen.dart';
import '../screens/sales_screen.dart';

GoRoute _route(String path, Widget Function() screen) {
  return GoRoute(
    path: path,
    pageBuilder: (context, state) =>
        NoTransitionPage<void>(key: state.pageKey, child: screen()),
  );
}

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/overview',
    routes: [
      _route('/overview', () => const OverviewScreen()),
      _route('/sales', () => const SalesScreen()),
      _route('/purchase', () => const PurchaseScreen()),
      _route('/inventory', () => const InventoryScreen()),
      _route('/notifications', () => const NotificationsScreen()),
    ],
  );
}
