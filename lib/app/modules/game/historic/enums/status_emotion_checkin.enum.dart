import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:flutter/material.dart';

enum StatusEmotionCheckInEnum {
  inexistente(-1, 'X', 'status_neutro.svg', 'X', AppColor.statusNeutro),
  naoMarcado(0, 'ND', 'status_neutro.svg', 'ND', AppColor.statusNeutro),
  muitoMal(
    1,
    'MUITO_MAL',
    'status_muito_mal.svg',
    'Muito mal',
    AppColor.statusMuitoMal,
  ),
  mal(2, 'MAL', 'status_mal.svg', 'Mal', AppColor.statusMal),
  neutro(3, 'NEUTRO', 'status_neutro.svg', 'Neutro', AppColor.statusNeutro),
  bem(4, 'BEM', 'status_feliz.svg', 'Bem', AppColor.statusBem),
  muitoBem(
    5,
    'MUITO_BEM',
    'status_muito_feliz.svg',
    'Muito bem',
    AppColor.statusMuitoBem,
  );

  final int code;
  final String key;
  final String icon;
  final String label;
  final Color iconColor;

  const StatusEmotionCheckInEnum(
    this.code,
    this.key,
    this.icon,
    this.label,
    this.iconColor,
  );

  /// caminho do ícone
  String get iconPath => 'assets/svg/$icon';

  /// busca pelo code (ex: 1 → muitoMal)
  static StatusEmotionCheckInEnum fromCode(int code) =>
      StatusEmotionCheckInEnum.values.firstWhere(
        (e) => e.code == code,
        orElse: () => StatusEmotionCheckInEnum.naoMarcado,
      );

  /// busca pela key (ex: "MAL" → mal)
  static StatusEmotionCheckInEnum fromKey(String key) =>
      StatusEmotionCheckInEnum.values.firstWhere(
        (e) => e.key == key,
        orElse: () => StatusEmotionCheckInEnum.naoMarcado,
      );

  String? toIconImage() {
    switch (this) {
      case StatusEmotionCheckInEnum.muitoBem:
        return "assets/svg/feedback_status_image_very_good.svg";
      case StatusEmotionCheckInEnum.bem:
        return "assets/svg/feedback_status_image_good.svg";
      case StatusEmotionCheckInEnum.neutro:
        return "assets/svg/feedback_status_image_neutral.svg";
      case StatusEmotionCheckInEnum.mal:
        return "assets/svg/feedback_status_image_bad.svg";
      case StatusEmotionCheckInEnum.muitoMal:
        return "assets/svg/feedback_status_image_very_bad.svg";
      case StatusEmotionCheckInEnum.inexistente:
        return null;
      case StatusEmotionCheckInEnum.naoMarcado:
        return null;
    }
  }
}

enum TypeMotionCheckInEnum {
  entrada(0, 'ENTRADA'),
  saida(1, 'SAIDA');

  final int code;
  final String label;

  const TypeMotionCheckInEnum(this.code, this.label);

  static TypeMotionCheckInEnum fromCode(int code) =>
      TypeMotionCheckInEnum.values.firstWhere(
        (e) => e.code == code,
        orElse: () => TypeMotionCheckInEnum.entrada,
      );
}

abstract class GetEmotionStatusCheckin {
  static String getIconByCode(int status) =>
      StatusEmotionCheckInEnum.fromCode(status).iconPath;

  static String getIconByKey(String status) =>
      StatusEmotionCheckInEnum.fromKey(status).iconPath;

  static Color getIconColorByKey(String status) =>
      StatusEmotionCheckInEnum.fromKey(status).iconColor;

  static String getLabelByCode(int status) =>
      StatusEmotionCheckInEnum.fromCode(status).label;

  static String getLabelByKey(String status) =>
      StatusEmotionCheckInEnum.fromKey(status).label;
}
