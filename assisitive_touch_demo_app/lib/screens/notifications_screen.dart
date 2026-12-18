import 'package:flutter/material.dart';

import '../widgets/demo_widgets.dart';
import '../widgets/main_bottom_navigation.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          DemoListTile(title: 'Low stock: Widget B-200', subtitle: '12 left, reorder point is 20', icon: Icons.warning_amber),
          DemoListTile(title: 'Invoice INV-1039 overdue', subtitle: 'Mori Supplies · 3 days', icon: Icons.error_outline),
          DemoListTile(title: 'PO-770 received', subtitle: 'Fuji Packaging · 15 Dec', icon: Icons.check_circle_outline),
          DemoListTile(title: 'New supplier request', subtitle: 'Hoshi Materials awaiting approval', icon: Icons.person_add_alt),
        ],
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 4),
    );
  }
}
