import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'assistive_touch/assistive_touch_scope.dart';
import 'assistive_touch/assistive_touch_storage.dart';
import 'core/app_destinations.dart';
import 'router/app_router.dart';
import 'widgets/main_bottom_navigation.dart';
import 'widgets/stockm_drawer.dart';

class StockMApp extends StatefulWidget {
  const StockMApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<StockMApp> createState() => _StockMAppState();
}

class _StockMAppState extends State<StockMApp> {
  late final GoRouter _router = createRouter();
  late final AssistiveTouchStorage _storage =
  AssistiveTouchStorage(widget.prefs);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StockM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1F6FEB),
      ),
      routerConfig: _router,
      // The single, global integration point. This builder sits ABOVE the
      // Router/Navigator, so the scope (and the button's position/state)
      // survives every route change.
      builder: (context, child) => AssistiveTouchScope(
        storage: _storage,
        bottomReserved: MainBottomNavigation.height,
        // Long press: four circles (Overview, Sales, Purchase, Notifications).
        // Evaluated on each long press so the current screen is highlighted.
        quickActionsBuilder: () {
          final path = _router.routerDelegate.currentConfiguration.uri.path;
          return [
            for (final d in appDestinations.where((d) => d.showInQuickMenu))
              AssistiveTouchAction(
                label: d.label,
                icon: d.icon,
                selectedIcon: d.selectedIcon,
                isSelected: path.startsWith(d.path),
                onSelected: () => _router.go(d.path),
              ),
          ];
        },
        drawerBuilder: (context, close) => StockMDrawer(
          // This context is above the Router, so we use the router instance
          // directly instead of GoRouter.of(context).
          currentPath: _router.routerDelegate.currentConfiguration.uri.path,
          onClose: close,
          onDestinationSelected: (destination) {
            _router.go(destination.path);
            close();
          },
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
