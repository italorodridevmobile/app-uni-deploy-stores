enum SkillLevelEnum {
  basico('BASIC', 'Básico'),
  intermediario('INTERMEDIATE', 'Intermediário'),
  avancado('ADVANCED', 'Avançado'),
  especialista('EXPERT', 'Especialista');

  final String key;
  final String label;

  const SkillLevelEnum(this.key, this.label);

  static SkillLevelEnum fromKey(String key) => SkillLevelEnum.values
      .firstWhere((e) => e.key == key, orElse: () => SkillLevelEnum.basico);
}
