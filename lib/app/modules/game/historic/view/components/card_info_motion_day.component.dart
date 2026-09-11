import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../config/fonts/fonts.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../enums/status_emotion_day.enum.dart';

class CardInfoMotionDayComponent extends StatefulWidget {
  String status;

  CardInfoMotionDayComponent({super.key, required this.status});

  @override
  State<CardInfoMotionDayComponent> createState() =>
      _CardInfoMotionDayComponentState();
}

class _CardInfoMotionDayComponentState
    extends State<CardInfoMotionDayComponent> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: GetEmotionDayStatus.getColorBackgroundByKey(widget.status),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsetsGeometry.all(10),
                child: SvgPicture.asset(
                  GetEmotionDayStatus.getIconByKey(widget.status),
                  colorFilter: ColorFilter.mode(
                    AppColor.light,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 10),
                child: SizedBox(
                  width: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextAppComponent(
                        value: GetEmotionDayStatus.getTitleKey(widget.status),
                        color: AppColor.pantone7722C,
                        textAlign: TextAlign.left,
                        fontFamily: AppFont.UnimedSlab,
                        fontWeight: FontWeight.w800,
                      ),
                      SizedBox(height: 8),
                      TextAppComponent(
                        value: GetEmotionDayStatus.getDescriptionByKey(
                          widget.status,
                        ),
                        textAlign: TextAlign.left,
                        fontFamily: AppFont.UnimedSans,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
