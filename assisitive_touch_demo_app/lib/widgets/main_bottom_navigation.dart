import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_destinations.dart';

class MainBottomNavigation extends StatelessWidget {
  const MainBottomNavigation({super.key, required this.currentIndex});

  /// Material 3 NavigationBar height; AssistiveTouchScope uses this to keep
  /// the floating button above the bar.
  static const double height = 80;

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: height,
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        if (index != currentIndex) context.go(appDestinations[index].path);
      },
      destinations: [
        for (final d in appDestinations)
          NavigationDestination(
            icon: Icon(d.icon),
            selectedIcon: Icon(d.selectedIcon),
            label: d.label,
          ),
      ],
    );
  }
}
