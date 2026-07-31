enum SkillCategoryEnum {
  tecnica('TECNICA', 'Técnica'),
  comportamental('COMPORTAMENTAL', 'Comportamental');

  final String key;
  final String label;

  const SkillCategoryEnum(this.key, this.label);

  static SkillCategoryEnum fromKey(String key) => SkillCategoryEnum.values
      .firstWhere((e) => e.key == key, orElse: () => SkillCategoryEnum.tecnica);
}
