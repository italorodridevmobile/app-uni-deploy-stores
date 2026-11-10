import 'package:app_colabora_unimedjp/app/config/fonts/fonts.dart';
import 'package:app_colabora_unimedjp/app/modules/game/attendance/model/types_attendance.dart';
import 'package:flutter/material.dart';

class CardStatusAchivement extends StatelessWidget {
  const CardStatusAchivement({super.key, required this.statusRoutineUser});

  final StatusRoutineUser statusRoutineUser;

  getTitleStatusRoutineUser() {
    switch (statusRoutineUser) {
      case StatusRoutineUser.constant:
        return "Parabéns! Você está mantendo uma ótima rotina!";
      case StatusRoutineUser.delayed:
        return "Atenção! Você tem check-ins pendentes.";
      case StatusRoutineUser.absent:
        return "Você deixou de realizar alguns check-ins de saída, o que impactou sua pontuação.";
      case StatusRoutineUser.nd:
        return "Status não disponível";
    }
  }

  getDescriptionStatusRoutineUser() {
    switch (statusRoutineUser) {
      case StatusRoutineUser.constant:
        return "Manter essa constância é uma ótima forma de acompanhar seu bem-estar e entender melhor como você se sente.";
      case StatusRoutineUser.delayed:
        return "Que tal reservar um momento para registrar como você está se sentindo? Seu bem-estar merece atenção.";
      case StatusRoutineUser.absent:
        return "Sentimos sua falta! Retome seus check-ins quando puder. É importante reservar um momento para cuidar de você.";
      case StatusRoutineUser.nd:
        return "Informações indisponíveis no momento.";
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
