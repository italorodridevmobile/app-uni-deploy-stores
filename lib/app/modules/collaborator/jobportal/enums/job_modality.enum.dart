enum JobModalityEnum {
  presencial('ON_SITE', 'Presencial'),
  remoto('REMOTE', 'Remoto'),
  hibrido('HYBRID', 'Híbrido');

  final String key;
  final String label;

  const JobModalityEnum(this.key, this.label);

  static JobModalityEnum fromKey(String key) => JobModalityEnum.values
      .firstWhere((e) => e.key == key, orElse: () => JobModalityEnum.presencial);
}
