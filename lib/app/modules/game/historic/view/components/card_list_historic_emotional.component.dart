import 'package:app_colabora_unimedjp/app/data/models/game/checkin_merge.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_crise/components/text.component.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../enums/status_emotion_checkin.enum.dart';

class CardListHistoricEmotionalComponent extends StatelessWidget {
  CheckInMergedModel data;

  CardListHistoricEmotionalComponent({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsGeometry.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextComponent(
            value: data.dateLabel.toString(),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: AppFont.UnimedSlab,
            color: AppColor.pantone7722C,
          ),
          const SizedBox(height: 8),
          infoIsNotSunday(),
        ],
      ),
    );
  }

  Widget infoIsSunday() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [Colors.white, AppColor.pantoneCFE2BC],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextComponent(
            value: 'Domingo',
            color: AppColor.pantone7722C,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  Widget infoIsNotSunday() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [Colors.white, AppColor.pantoneCFE2BC],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          data.checkInInit.isNotEmpty
              ? Row(
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.all(8),
                      child: SvgPicture.asset(
                        GetEmotionStatusCheckin.getIconByKey(
                          data.emotionalStatusInit!,
                        ),
                        width: 30,
                        height: 30,
                        colorFilter: ColorFilter.mode(
                          GetEmotionStatusCheckin.getIconColorByKey(
                            data.emotionalStatusInit!,
                          ),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextComponent(
                          value: GetEmotionStatusCheckin.getLabelByKey(
                            data.emotionalStatusInit!,
                          ),
                          fontSize: 11,
                          fontFamily: AppFont.UnimedSlab,
                          fontWeight: FontWeight.bold,
                          color: AppColor.pantone7722C,
                        ),
                        TextComponent(
                          value: 'Entrada - ${data.checkInInit}',
                          fontSize: 8,
                          fontFamily: AppFont.UnimedSlab,
                          color: AppColor.pantone7722C,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ],
                )
              : alertCheckIn(data, 'Entrada'),
          data.checkInFinal.isNotEmpty
              ? Row(
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.all(8),
                      child: SvgPicture.asset(
                        GetEmotionStatusCheckin.getIconByKey(
                          data.emotionalStatusFinal!,
                        ),
                        width: 30,
                        height: 30,
                        colorFilter: ColorFilter.mode(
                          GetEmotionStatusCheckin.getIconColorByKey(
                            data.emotionalStatusFinal!,
                          ),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextComponent(
                          value: GetEmotionStatusCheckin.getLabelByKey(
                            data.emotionalStatusFinal!,
                          ),
                          fontSize: 11,
                          fontFamily: AppFont.UnimedSlab,
                          fontWeight: FontWeight.bold,
                          color: AppColor.pantone7722C,
                        ),
                        TextComponent(
                          value: 'Saída - ${data.checkInFinal}',
                          fontSize: 8,
                          fontFamily: AppFont.UnimedSlab,
                          color: AppColor.pantone7722C,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ],
                )
              : alertCheckIn(data, 'Saída'),
        ],
      ),
    );
  }

  Widget alertCheckIn(CheckInMergedModel data, type) {
    int dayCurrentDay = DateTime.now().day;
    int dayCheckIn = DateTime.parse(data.dateKey.toString()).day;
    bool showAlert = false;

    if (dayCurrentDay == dayCheckIn) {
      showAlert = true;
    } else {
      showAlert = false;
    }

    return showAlert == true
        ? Row(
            children: [
              Padding(
                padding: EdgeInsetsGeometry.all(8),
                child: SizedBox(
                  width: 25,
                  height: 25,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColor.pantone382C,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextComponent(
                    value: type,
                    fontSize: 11,
                    fontFamily: AppFont.UnimedSlab,
                    fontWeight: FontWeight.bold,
                    color: AppColor.pantone7722C,
                  ),
                  TextComponent(
                    value: 'Aguardando',
                    fontSize: 8,
                    fontFamily: AppFont.UnimedSlab,
                    color: AppColor.pantone7722C,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ],
          )
        : Row(
            children: [
              Padding(
                padding: EdgeInsetsGeometry.all(8),
                child: SizedBox(
                  child: data.exists == false
                      ? Icon(Icons.error, color: AppColor.danger, size: 33)
                      : Icon(
                          Icons.error,
                          color: AppColor.pantone1585C,
                          size: 33,
                        ),
                ),
              ),
              const SizedBox(width: 2),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextComponent(
                    value: type,
                    fontSize: 11,
                    fontFamily: AppFont.UnimedSlab,
                    fontWeight: FontWeight.bold,
                    color: AppColor.pantone7722C,
                  ),
                  TextComponent(
                    value: 'Não marcado',
                    fontSize: 8,
                    fontFamily: AppFont.UnimedSlab,
                    color: AppColor.pantone1585C,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ],
          );
  }
}
