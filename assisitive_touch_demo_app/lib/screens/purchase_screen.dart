import 'package:flutter/material.dart';

import '../widgets/demo_widgets.dart';
import '../widgets/main_bottom_navigation.dart';

class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Purchase')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          DemoListTile(title: 'PO-771 · Nippon Parts', subtitle: 'Awaiting delivery', trailing: '¥310,000', icon: Icons.local_shipping_outlined),
          DemoListTile(title: 'PO-770 · Fuji Packaging', subtitle: 'Received · 15 Dec', trailing: '¥74,200', icon: Icons.local_shipping_outlined),
          DemoListTile(title: 'PO-769 · Hoshi Materials', subtitle: 'Draft', trailing: '¥205,800', icon: Icons.edit_note),
          DemoListTile(title: 'PO-768 · Nippon Parts', subtitle: 'Received · 11 Dec', trailing: '¥129,400', icon: Icons.local_shipping_outlined),
        ],
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 2),
    );
  }
}
