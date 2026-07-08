import 'dart:ui';

import 'package:app_colabora_unimedjp/app/modules/utils/extensions/date_time_extensions.dart';
import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../../data/models/collaborator/vaccine.model.dart';
import '../../../../utils/components/button_app.component.dart';
import '../../../../utils/components/text_app.component.dart';
import '../../controller/vacinnes.controller.dart';
import '../../enums/status_vaccine.enum.dart';

class CardVaccineComponent extends StatelessWidget {
  final VacinnesController ctrl;
  final VaccineModel data;
  final VoidCallback onAddMyCalendar;

  const CardVaccineComponent({
    super.key,
    required this.ctrl,
    required this.data,
    required this.onAddMyCalendar,
  });

  @override
  Widget build(BuildContext context) {
    final status = data.getStatusNextDose();

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColor.neutral2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 8,
                child: TextAppComponent(
                  value: data.dose != null
                      ? '${data.name.toUpperCase()} - ${data.dose.toString().toUpperCase()}º Dose'
                      : data.name.toUpperCase(),
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: AppColor.pantone348C,
                ),
              ),
              Flexible(
                flex: 3,
                child: TextAppComponent(
                  value: data.dtApplication.formatDatePT(),
                  fontSize: 13,
                  color: AppColor.neutral1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          TextAppComponent(
            value: validStatusLabel(status),
            fontWeight: FontWeight.w800,
            fontSize: 12,
            color: validColorStatus(status),
          ),

          const SizedBox(height: 8),

          if (status == StatusVaccineEnum.tomar)
            FutureBuilder<bool>(
              future: ctrl.eventExists(data),
              builder: (context, snapshot) {
                final hasSchedule = snapshot.data ?? false;

                if (!hasSchedule) {
                  return ButtonAppComponent(
                    label: "Marcar na minha agenda",
                    color: AppColor.pantone348C,
                    textColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    onPressed: onAddMyCalendar,
                  );
                }

                return TextAppComponent(
                  value: 'Marcado na sua agenda ✓',
                  color: AppColor.statusBem,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                );
              },
            ),

          const SizedBox(height: 6),
        ],
      ),
    );
  }

  String validStatusLabel(String status) {
    switch (status) {
      case StatusVaccineEnum.emDia:
        return 'Você já tomou as doses recomendadas ✓';

      case StatusVaccineEnum.tomar:
        final nextDate = data.getNextDoseDate()?.formatDatePT();
        return 'Próxima dose recomendada: $nextDate';

      default:
        return 'Consultar Medicina Ocupacional, ramal 8629';
    }
  }

  Color validColorStatus(String status) {
    switch (status) {
      case StatusVaccineEnum.emDia:
        return AppColor.statusBem;

      case StatusVaccineEnum.tomar:
        return AppColor.statusMuitoMal;

      default:
        return AppColor.statusMal;
    }
  }
}
