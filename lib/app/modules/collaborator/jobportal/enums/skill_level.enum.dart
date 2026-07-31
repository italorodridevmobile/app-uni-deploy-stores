enum SkillLevelEnum {
  basico('BASICO', 'Básico'),
  intermediario('INTERMEDIARIO', 'Intermediário'),
  avancado('AVANCADO', 'Avançado'),
  especialista('ESPECIALISTA', 'Especialista');

  final String key;
  final String label;

  const SkillLevelEnum(this.key, this.label);

  static SkillLevelEnum fromKey(String key) => SkillLevelEnum.values
      .firstWhere((e) => e.key == key, orElse: () => SkillLevelEnum.basico);
}
