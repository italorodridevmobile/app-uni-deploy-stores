import 'package:app_colabora_unimedjp/app/services/checkin.services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:get/get.dart';
import 'package:loading_overlay/loading_overlay.dart';

import '../../../../config/colors/colors.dart';
import '../../../../config/fonts/fonts.dart';
import '../../../../services/config.service.dart';
import '../../../utils/components/alerts/info_list_clear_app.component.dart';
import '../../../utils/components/dropdown_app.component.dart';
import '../../../utils/components/progress_app.component.dart';
import '../../../utils/components/slide_app.component.dart';
import '../../../utils/components/toolbars/toolbar_app.component.dart';
import '../controller/historic.controller.dart';
import 'components/card_info_motion_day.component.dart';
import 'components/card_list_historic_emotional.component.dart';
import 'components/card_statistics_physical.component.dart';

class HistoricEmotional extends StatefulWidget {
  HistoricController ctrl;

  HistoricEmotional({super.key, required this.ctrl});

  @override
  State<HistoricEmotional> createState() => _HistoricMotionState();
}

class _HistoricMotionState extends State<HistoricEmotional> {
  final ConfigService configService = Get.find<ConfigService>();
  final CheckInsService checkInService = Get.find<CheckInsService>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Obx(() {
        return LoadingOverlay(
          isLoading: configService.isLoading,
          progressIndicator: ProgressAppComponent(),
          child: Scaffold(
            appBar: AppBar(
              bottom: PreferredSize(
                preferredSize: Size(double.infinity, 0),
                child: ToolbarAppComponent(
                  onPressedMenu: () {},
                  title: 'Histórico emocional',
                ),
              ),
            ),
            body: SafeArea(
              child: Padding(
                padding: EdgeInsetsGeometry.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        TextComponent(
                          value: 'Feedback',
                          fontFamily: AppFont.UnimedSlab,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColor.pantone348C,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    ValueListenableBuilder(
                      valueListenable: checkInService.statusEmotion,
                      builder: (context, status, child) {
                        return CarrouselWidgetComponent(
                          onPageLongClick: (changeIndex) {},
                          heightBox: 160,
                          listWidgets: [
                            CardInfoMotionDayComponent(status: status),
                            CardStatisticsPhysicalComponent(),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextComponent(
                          value: 'Check-ins',
                          fontFamily: AppFont.UnimedSlab,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColor.pantone348C,
                        ),
                        SizedBox(
                          width: 130,
                          child: DropDownAppComponent(
                            primaryColor: AppColor.pantone348C,
                            initialValue: checkInService.currentMonth,
                            menuItemData: widget.ctrl.generateMonthsSelect(),
                            onChanged: (monthIndex) {
                              checkInService.getHistoricMonth(
                                newMonth: monthIndex,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Divider(height: 0, color: AppColor.neutral2),
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: checkInService.allCheckInsMonth,
                        builder: (context, items, child) {
                          return items.isNotEmpty
                              ? ListView.builder(
                                  itemCount: items.length,
                                  itemBuilder: (context, index) {
                                    final item = items[index];
                                    return CardListHistoricEmotionalComponent(
                                      data: item,
                                    );
                                  },
                                )
                              : Center(
                                  child: InfoListClearAppComponent(
                                    message:
                                        'Não existem check-ins para exibir.',
                                  ),
                                );
                        },
                      ),
                    ),
                    Divider(height: 0, color: AppColor.neutral2),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
