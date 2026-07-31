enum LanguageLevelEnum {
  basico('BASICO', 'Básico'),
  intermediario('INTERMEDIARIO', 'Intermediário'),
  avancado('AVANCADO', 'Avançado'),
  fluente('FLUENTE', 'Fluente'),
  nativo('NATIVO', 'Nativo');

  final String key;
  final String label;

  const LanguageLevelEnum(this.key, this.label);

  static LanguageLevelEnum fromKey(String key) => LanguageLevelEnum.values
      .firstWhere((e) => e.key == key, orElse: () => LanguageLevelEnum.basico);
}
