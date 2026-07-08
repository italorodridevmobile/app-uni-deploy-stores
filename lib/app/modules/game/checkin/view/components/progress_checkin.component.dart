import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../services/checkin.services.dart';
import '../../../../utils/components/text_app.component.dart';

class ProgressCheckInComponent extends StatefulWidget {
  const ProgressCheckInComponent({super.key});

  @override
  State<ProgressCheckInComponent> createState() =>
      _ProgressCheckInComponentState();
}

class _ProgressCheckInComponentState extends State<ProgressCheckInComponent> {
  final CheckInsService checkInService = Get.find<CheckInsService>();
  final totalDay = 2;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // -> Checkins concluidos de um total de 2 ao dia
      double progress = checkInService.checkInsDay.length / totalDay;
      int currentCheckIn = checkInService.checkInsDay.length;

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextAppComponent(
              value:
                  'Você realizou ${currentCheckIn.toString()}/${totalDay.toString()} check-ins do dia',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColor.pantone7722C,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Container(
                color: AppColor.neutral2.withAlpha(50),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Stack(
                    children: [
                      // Fundo branco da barra
                      Container(
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(62),
                          color: Colors.grey.shade200,
                        ),
                      ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Barra de progresso
                          return AnimatedContainer(
                            curve: Curves.bounceInOut,
                            duration: Duration(seconds: 3),
                            height: 20,
                            width: constraints.maxWidth * progress,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              gradient: const LinearGradient(
                                colors: [
                                  AppColor.pantone348C,
                                  AppColor.pantone382C,
                                ],
                              ),
                            ),
                            alignment: Alignment.centerRight,
                            child: progress > 0
                                ? const Padding(
                                    padding: EdgeInsets.only(right: 4),
                                    child: Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  )
                                : Container(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
