enum JobTypeEnum {
  efetivo('EFETIVO', 'Efetivo'),
  temporario('TEMPORARIO', 'Temporário'),
  estagio('ESTAGIO', 'Estágio'),
  aprendiz('APRENDIZ', 'Jovem Aprendiz');

  final String key;
  final String label;

  const JobTypeEnum(this.key, this.label);

  static JobTypeEnum fromKey(String key) => JobTypeEnum.values
      .firstWhere((e) => e.key == key, orElse: () => JobTypeEnum.efetivo);
}
