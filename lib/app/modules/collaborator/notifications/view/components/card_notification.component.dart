import 'package:app_colabora_unimedjp/app/data/models/collaborator/notification.model.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/extensions/date_time_extensions.dart';
import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/text_app.component.dart';

class CardNotificationComponent extends StatefulWidget {
  final NotificationModel data;

  const CardNotificationComponent({super.key, required this.data});

  @override
  State<CardNotificationComponent> createState() =>
      _CardNotificationComponentState();
}

class _CardNotificationComponentState extends State<CardNotificationComponent> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20),
      child: Card(
        elevation: 0,
        color: AppColor.highlight6.withAlpha(80),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {},
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColor.highlight6.withAlpha(50),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsetsGeometry.only(
                    left: 20,
                    right: 20,
                    top: 10,
                    bottom: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TextAppComponent(
                          value: 'Notificação',
                          fontWeight: FontWeight.w800,
                          color: AppColor.pantone7722C,
                          fontSize: 14,
                        ),
                      ),
                      Icon(
                        Icons.notifications_active_outlined,
                        color: AppColor.pantone348C,
                        size: 25,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: EdgeInsetsGeometry.only(
                  left: 20,
                  right: 20,
                  top: 10,
                  bottom: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextAppComponent(
                      value: widget.data.title,
                      fontWeight: FontWeight.w800,
                      color: AppColor.pantone7722C,
                      fontSize: 14,
                    ),
                    TextAppComponent(
                      value: widget.data.message.toString(),
                      color: AppColor.pantone7722C,
                      fontSize: 14,
                    ),
                    TextAppComponent(
                      value: DateTimeExtensions.formatDate(
                        widget.data.date.toString(),
                        'dd/MM/yyyy',
                      ),
                      color: AppColor.pantone348C,
                      fontSize: 14,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
