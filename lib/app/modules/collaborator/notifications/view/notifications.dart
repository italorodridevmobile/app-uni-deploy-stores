import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/tab_app.component.dart';
import '../../../utils/components/text_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../../../utils/extensions/date_time_extensions.dart';
import '../controller/notifications.controller.dart';
import 'components/card_notification.component.dart';

class NotificationsPage extends GetView<NotificationsController> {
  final ConfigService configService = Get.find<ConfigService>();

  NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(double.infinity, 0),
          child: ToolbarAppComponent(
            showMenu: false,
            onPressedBack: () {
              Get.back();
            },
            onPressedMenu: () {},
            title: "Notificações",
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 30),
              Center(
                child: TextAppComponent(
                  value: 'Notificações',
                  textAlign: TextAlign.center,
                  fontFamily: AppFont.UnimedSlab,
                  fontSize: 24,
                  color: AppColor.pantone348C,
                ),
              ),
              SizedBox(height: 20),
              buildMonthSelector(),
              SizedBox(height: 20),
              TabsAppComponent(
                fontSize: 18,
                titlesTabs: ['Minhas', 'Geral'],
                contentTabs: [buildNotifications(), buildNotifications()],
                onChangeIndex: controller.onChangeTab,
              ),
            ],
          ),
        ),
      ),
    );
  }

  buildMonthSelector() {
    return ValueListenableBuilder<DateTime>(
      valueListenable: controller.selectedMonth,
      builder: (context, month, child) {
        final canGoNext = controller.canGoToNextMonth;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: controller.previousMonth,
              icon: Icon(Icons.chevron_left, color: AppColor.pantone348C),
            ),
            SizedBox(
              width: 180,
              child: TextAppComponent(
                value:
                    '${DateTimeExtensions.getMonthLabel(month.month)} de ${month.year}',
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w800,
                color: AppColor.pantone7722C,
                fontSize: 16,
              ),
            ),
            IconButton(
              onPressed: canGoNext ? controller.nextMonth : null,
              icon: Icon(
                Icons.chevron_right,
                color: canGoNext ? AppColor.pantone348C : AppColor.neutral2,
              ),
            ),
          ],
        );
      },
    );
  }

  buildNotifications() {
    return Column(
      children: [
        Divider(height: 0, color: AppColor.neutral2),
        SizedBox(
          height: 600,
          child: ValueListenableBuilder(
            valueListenable: controller.listNotificationsFilter,
            builder: (context, items, child) {
              return items.isNotEmpty
                  ? NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.pixels >=
                            notification.metrics.maxScrollExtent - 200) {
                          controller.loadMore();
                        }
                        return false;
                      },
                      child: ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return CardNotificationComponent(data: item);
                        },
                      ),
                    )
                  : Obx(() {
                      final isLoading = configService.isLoading;
                      return Padding(
                        padding: EdgeInsetsGeometry.all(10),
                        child: isLoading
                            ? ProgressAppComponent()
                            : InfoListClearAppComponent(
                                message:
                                    'Nenhuma notificação para exibir no momento.',
                              ),
                      );
                    });
            },
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: controller.isLoadingMore,
          builder: (context, loading, child) => loading
              ? LinearProgressIndicator(color: AppColor.pantone348C)
              : Divider(height: 0, color: AppColor.neutral2),
        ),
      ],
    );
  }
}
