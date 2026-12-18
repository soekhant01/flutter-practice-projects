import 'package:flutter/material.dart';

class AppDestination {
  const AppDestination({
    required this.label,
    required this.path,
    required this.icon,
    required this.selectedIcon,
    this.showInQuickMenu = false,
  });

  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;

  /// Shown as a circle in the assistive button's long-press menu.
  final bool showInQuickMenu;
}

const List<AppDestination> appDestinations = [
  AppDestination(
    label: 'Overview',
    path: '/overview',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    showInQuickMenu: true,
  ),
  AppDestination(
    label: 'Sales',
    path: '/sales',
    icon: Icons.point_of_sale_outlined,
    selectedIcon: Icons.point_of_sale,
    showInQuickMenu: true,
  ),
  AppDestination(
    label: 'Purchase',
    path: '/purchase',
    icon: Icons.shopping_cart_outlined,
    selectedIcon: Icons.shopping_cart,
    showInQuickMenu: true,
  ),
  AppDestination(
    label: 'Inventory',
    path: '/inventory',
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2,
  ),
  AppDestination(
    label: 'Notifications',
    path: '/notifications',
    icon: Icons.notifications_outlined,
    selectedIcon: Icons.notifications,
    showInQuickMenu: true,
  ),
];
