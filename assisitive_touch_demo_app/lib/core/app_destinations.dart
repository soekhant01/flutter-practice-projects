import 'package:flutter/material.dart';

class AppDestination {
  const AppDestination({
    required this.label,
    required this.path,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
}

const List<AppDestination> appDestinations = [
  AppDestination(
    label: 'Overview',
    path: '/overview',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
  ),
  AppDestination(
    label: 'Sales',
    path: '/sales',
    icon: Icons.point_of_sale_outlined,
    selectedIcon: Icons.point_of_sale,
  ),
  AppDestination(
    label: 'Purchase',
    path: '/purchase',
    icon: Icons.shopping_cart_outlined,
    selectedIcon: Icons.shopping_cart,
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
  ),
];
