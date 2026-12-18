import 'package:flutter/material.dart';

import '../widgets/demo_widgets.dart';
import '../widgets/main_bottom_navigation.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          DemoListTile(title: 'INV-1042 · Tanaka Trading', subtitle: 'Paid · 14 Dec', trailing: '¥182,000'),
          DemoListTile(title: 'INV-1041 · Sakura Foods', subtitle: 'Due in 5 days', trailing: '¥96,500'),
          DemoListTile(title: 'INV-1040 · Aoi Retail', subtitle: 'Paid · 12 Dec', trailing: '¥240,300'),
          DemoListTile(title: 'INV-1039 · Mori Supplies', subtitle: 'Overdue · 3 days', trailing: '¥58,900'),
          DemoListTile(title: 'INV-1038 · Kita Hardware', subtitle: 'Paid · 9 Dec', trailing: '¥121,000'),
        ],
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 1),
    );
  }
}
