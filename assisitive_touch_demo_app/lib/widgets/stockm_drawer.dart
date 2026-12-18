import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_destinations.dart';

class StockMDrawer extends StatelessWidget {
  const StockMDrawer({
    super.key,
    required this.currentPath,
    required this.onDestinationSelected,
    required this.onClose,
  });

  final String currentPath;
  final ValueChanged<AppDestination> onDestinationSelected;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final width = math.min(320.0, MediaQuery.sizeOf(context).width * 0.82);

    return SizedBox(
      width: width,
      child: Material(
        elevation: 16,
        color: scheme.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.inventory_2,
                          color: scheme.onPrimaryContainer),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('StockM', style: textTheme.titleLarge),
                        Text(
                          'Business management',
                          style: textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final d in appDestinations)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: ListTile(
                          selected: currentPath.startsWith(d.path),
                          selectedTileColor:
                              scheme.primaryContainer.withValues(alpha: 0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: Icon(currentPath.startsWith(d.path)
                              ? d.selectedIcon
                              : d.icon),
                          title: Text(d.label),
                          onTap: () => onDestinationSelected(d),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Demo build 1.0.0',
                  style: textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
