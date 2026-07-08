import 'package:app_colabora_unimedjp/app/data/models/game/checkin_historic.model.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/chart_line_app.component.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../services/checkin.services.dart';
import '../../enums/status_emotion_checkin.enum.dart';

class CardStatisticsPhysicalComponent extends StatefulWidget {
  CardStatisticsPhysicalComponent({super.key});

  @override
  State<CardStatisticsPhysicalComponent> createState() =>
      _CardInfoMotionDayComponentState();
}

class _CardInfoMotionDayComponentState
    extends State<CardStatisticsPhysicalComponent> {
  final CheckInsService checkinService = Get.find<CheckInsService>();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppColor.pantone7722C,
      ),
      child: SizedBox(
        child: ValueListenableBuilder(
          valueListenable: checkinService.allCheckIns,
          builder: (context, checkIns, child) {
            return ChartLineAppComponent(listData: prepareData(checkIns));
          },
        ),
      ),
    );
  }

  prepareData(List<CheckInHistoricModel> data) {
    List<FlSpot> newList = [];
    for (var i in data) {
      if (i.physicalStatus != 'X') {
        DateTime date = DateTime.parse(i.dateTime.toString());
        newList.add(
          FlSpot(
            date.day.toDouble(),
            getNumberStatus(i.physicalStatus.toString()).toDouble(),
          ),
        );
      }
    }
    return newList;
  }

  int getNumberStatus(String status) {
    return StatusEmotionCheckInEnum.fromKey(status).code;
  }
}
