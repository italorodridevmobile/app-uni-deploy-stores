import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/model/types_attendance.dart';
import 'package:flutter/material.dart';

class CardStatusAchivement extends StatelessWidget {
  const CardStatusAchivement({super.key, required this.statusRoutineUser});

  final StatusRoutineUser statusRoutineUser;

  getTitleStatusRoutineUser() {
    switch (statusRoutineUser) {
      case StatusRoutineUser.constant:
        return "Parabéns por manter uma rotina positiva!";
      case StatusRoutineUser.delayed:
        return "Alguns check-ins estão atrasados.";
      case StatusRoutineUser.absent:
        return "Percebemos alguns atrasos.";
      case StatusRoutineUser.nd:
        return "ND";
    }
  }

  getDescriptionStatusRoutineUser() {
    switch (statusRoutineUser) {
      case StatusRoutineUser.constant:
        return "Sua presença constante mostra compromisso e responsabilidade no trabalho.";
      case StatusRoutineUser.delayed:
        return "Organizar seus horários pode ajudar a manter seu bem-estar em dia.";
      case StatusRoutineUser.absent:
        return "Organizar seus horários pode ajudar a começar o dia com mais tranquilidade.";
      case StatusRoutineUser.nd:
        return "ND";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: statusRoutineUser.toColor(),
        borderRadius: BorderRadius.circular(25),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: getTitleStatusRoutineUser(),
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: " ${getDescriptionStatusRoutineUser()}"),
          ],
          style: TextStyle(
            fontSize: 16,
            color: statusRoutineUser.getTextContrastColor(),
            fontFamily: AppFont.UnimedSans,
          ),
        ),
      ),
    );
  }
}
