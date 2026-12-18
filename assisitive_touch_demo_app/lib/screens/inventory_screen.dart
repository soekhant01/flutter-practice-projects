import 'package:flutter/material.dart';

import '../widgets/demo_widgets.dart';
import '../widgets/main_bottom_navigation.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          DemoListTile(title: 'Widget A-100', subtitle: 'SKU 100-A · Shelf B2', trailing: '420 pcs', icon: Icons.inventory_2_outlined),
          DemoListTile(title: 'Widget B-200', subtitle: 'SKU 200-B · Shelf C1', trailing: '12 pcs', icon: Icons.warning_amber),
          DemoListTile(title: 'Connector Kit', subtitle: 'SKU 310-K · Shelf A4', trailing: '86 pcs', icon: Icons.inventory_2_outlined),
          DemoListTile(title: 'Shipping Box M', subtitle: 'SKU 900-M · Shelf D3', trailing: '1,150 pcs', icon: Icons.inventory_2_outlined),
          DemoListTile(title: 'Label Roll', subtitle: 'SKU 950-L · Shelf D1', trailing: '5 pcs', icon: Icons.warning_amber),
        ],
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 3),
    );
  }
}
