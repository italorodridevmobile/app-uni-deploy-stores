enum JobTypeEnum {
  efetivo('CLT', 'Efetivo'),
  pj('PJ', 'PJ'),
  temporario('TEMPORARY', 'Temporário'),
  estagio('INTERNSHIP', 'Estágio'),
  aprendiz('APPRENTICE', 'Jovem Aprendiz');

  final String key;
  final String label;

  const JobTypeEnum(this.key, this.label);

  static JobTypeEnum fromKey(String key) => JobTypeEnum.values
      .firstWhere((e) => e.key == key, orElse: () => JobTypeEnum.efetivo);
}
