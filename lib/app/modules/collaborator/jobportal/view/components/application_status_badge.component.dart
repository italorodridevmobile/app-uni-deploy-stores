import 'package:flutter/material.dart';

import '../../../../utils/components/text_app.component.dart';
import '../../enums/application_status.enum.dart';

class ApplicationStatusBadgeComponent extends StatelessWidget {
  final ApplicationStatusEnum status;

  const ApplicationStatusBadgeComponent({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: status.color[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextAppComponent(
        value: status.label,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: status.color[500],
      ),
    );
  }
}
