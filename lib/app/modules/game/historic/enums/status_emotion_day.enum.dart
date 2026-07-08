import 'dart:ui';

import '../../../../config/colors/colors.dart';

enum StatusEmotionDayEnum {
  naoMarcado(
    'ND',
    'Você ainda não fez seu check-in do dia',
    'Não esqueça de fazer seu check-in hoje.',
    'status_mal.svg',
    AppColor.malBackground,
  ),
  muitoMal(
    'MUITO_MAL',
    'Tem dias que pesam mais. Lembre-se: você não está só.',
    'Cuide-se com carinho e, se precisar, procure ajuda. Conte com a gente!',
    'status_muito_mal.svg',
    AppColor.muitoMalBackground,
  ),
  mal(
    'MAL',
    'Perceber como você está já é um grande passo. ',
    'Priorize o que te faz bem e, se precisar, busque apoio. Sua saúde importa!',
    'status_mal.svg',
    AppColor.malBackground,
  ),
  neutro(
    'NEUTRO',
    'Tudo bem ter dias mais tranquilos',
    'Seu cuidado diário faz toda a diferença para o seu bem-estar. Estamos juntos nessa!',
    'status_neutro.svg',
    AppColor.neutroBackground,
  ),
  bem(
    'BEM',
    'Você está indo muito bem!',
    'Respeitar o próprio ritmo também é cuidar de si. Siga em frente, um passo de cada vez.',
    'status_feliz.svg',
    AppColor.bemBackground,
  ),
  muitoBem(
    'MUITO_BEM',
    'Que ótimo ver você se sentindo tão bem!',
    'Continue cuidando da sua saúde e celebrando cada conquista no seu dia.',
    'status_muito_feliz.svg',
    AppColor.muitoBembackground,
  );

  final String key;
  final String title;
  final String description;
  final String icon;
  final Color color;

  const StatusEmotionDayEnum(
    this.key,
    this.title,
    this.description,
    this.icon,
    this.color,
  );

  /// caminho do ícone
  String get iconPath => 'assets/svg/$icon';

  /// busca pela key (ex: "MAL" → mal)
  static StatusEmotionDayEnum fromKey(String key) =>
      StatusEmotionDayEnum.values.firstWhere(
        (e) => e.key == key,
        orElse: () => StatusEmotionDayEnum.naoMarcado,
      );
}

abstract class GetEmotionDayStatus {
  static String getIconByKey(String status) =>
      StatusEmotionDayEnum.fromKey(status).iconPath;

  static String getTitleKey(String status) =>
      StatusEmotionDayEnum.fromKey(status).title;

  static String getDescriptionByKey(String status) =>
      StatusEmotionDayEnum.fromKey(status).description;

  static Color getColorBackgroundByKey(String status) =>
      StatusEmotionDayEnum.fromKey(status).color;
}
