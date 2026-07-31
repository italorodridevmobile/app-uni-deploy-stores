enum InterestTypeEnum {
  area('AREA', 'Área de interesse'),
  vaga('VAGA', 'Vaga específica');

  final String key;
  final String label;

  const InterestTypeEnum(this.key, this.label);

  static InterestTypeEnum fromKey(String key) => InterestTypeEnum.values
      .firstWhere((e) => e.key == key, orElse: () => InterestTypeEnum.area);
}
