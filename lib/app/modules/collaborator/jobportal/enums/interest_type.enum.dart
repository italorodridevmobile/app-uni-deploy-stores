enum InterestTypeEnum {
  area('CAREER_AREA', 'Área de interesse'),
  vaga('JOB', 'Vaga específica'),
  cargo('POSITION', 'Cargo de interesse'),
  similares('SIMILAR_OPPORTUNITIES', 'Oportunidades semelhantes');

  final String key;
  final String label;

  const InterestTypeEnum(this.key, this.label);

  static InterestTypeEnum fromKey(String key) => InterestTypeEnum.values
      .firstWhere((e) => e.key == key, orElse: () => InterestTypeEnum.area);
}
