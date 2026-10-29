import 'package:flutter/material.dart';

import '../../../../utils/components/text_app.component.dart';

/// Etiqueta colorida de status (doação, item ou necessidade).
class FoodDonationBadgeComponent extends StatelessWidget {
  final (String, Color) status;

  const FoodDonationBadgeComponent({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = status;
    if (label.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextAppComponent(
        value: label,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
