import 'package:flutter/material.dart';

import '../models/property.dart';
import 'property_card.dart';

class PropertyGrid extends StatelessWidget {
  const PropertyGrid({
    super.key,
    required this.properties,
    this.maxItems,
  });

  final List<Property> properties;
  final int? maxItems;

  @override
  Widget build(BuildContext context) {
    final items = maxItems == null
        ? properties
        : properties.take(maxItems!).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1040
            ? 3
            : constraints.maxWidth >= 660
                ? 2
                : 1;
        const spacing = 22.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final property in items)
              PropertyCard(property: property, width: width),
          ],
        );
      },
    );
  }
}
