import 'package:flutter/material.dart';

import '../widgets/demo_widgets.dart';
import '../widgets/main_bottom_navigation.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Overview')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Row(children: [
            Expanded(child: StatCard(label: 'Revenue (MTD)', value: '¥4.2M', icon: Icons.trending_up)),
            SizedBox(width: 12),
            Expanded(child: StatCard(label: 'Open orders', value: '38', icon: Icons.pending_actions)),
          ]),
          SizedBox(height: 12),
          Row(children: [
            Expanded(child: StatCard(label: 'Low stock items', value: '7', icon: Icons.warning_amber)),
            SizedBox(width: 12),
            Expanded(child: StatCard(label: 'Suppliers', value: '24', icon: Icons.local_shipping_outlined)),
          ]),
          SizedBox(height: 24),
          DemoListTile(title: 'Daily summary', subtitle: 'Sales up 6% vs. yesterday', icon: Icons.insights),
          DemoListTile(title: 'Cash position', subtitle: 'Updated 10 minutes ago', trailing: '¥1.8M', icon: Icons.account_balance_wallet_outlined),
        ],
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 0),
    );
  }
}
