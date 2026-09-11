enum LanguageLevelEnum {
  basico('BASIC', 'Básico'),
  intermediario('INTERMEDIATE', 'Intermediário'),
  avancado('ADVANCED', 'Avançado'),
  fluente('FLUENT', 'Fluente'),
  nativo('NATIVE', 'Nativo');

  final String key;
  final String label;

  const LanguageLevelEnum(this.key, this.label);

  static LanguageLevelEnum fromKey(String key) => LanguageLevelEnum.values
      .firstWhere((e) => e.key == key, orElse: () => LanguageLevelEnum.basico);
}
