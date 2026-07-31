import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/jobportal/application_timeline.model.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../../../utils/extensions/date_time_extensions.dart';

class ApplicationTimelineComponent extends StatelessWidget {
  final List<ApplicationTimelineModel> timeline;

  const ApplicationTimelineComponent({super.key, required this.timeline});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(timeline.length, (index) {
        final item = timeline[index];
        final isLast = index == timeline.length - 1;
        final date = DateTime.tryParse(item.data);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isLast ? AppColor.pantone382C : AppColor.pantone348C,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(width: 2, color: AppColor.neutral3),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextAppComponent(
                        value: item.status.label,
                        fontWeight: FontWeight.w800,
                        color: AppColor.pantone7722C,
                        fontSize: 14,
                      ),
                      if (date != null)
                        TextAppComponent(
                          value: date.formatDatePT(),
                          fontSize: 12,
                          color: AppColor.neutral1,
                        ),
                      if (item.descricao != null && item.descricao!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: TextAppComponent(
                            value: item.descricao!,
                            fontSize: 12,
                            color: AppColor.pantone348C,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
