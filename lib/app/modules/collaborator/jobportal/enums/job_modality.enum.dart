enum JobModalityEnum {
  presencial('PRESENCIAL', 'Presencial'),
  remoto('REMOTO', 'Remoto'),
  hibrido('HIBRIDO', 'Híbrido');

  final String key;
  final String label;

  const JobModalityEnum(this.key, this.label);

  static JobModalityEnum fromKey(String key) => JobModalityEnum.values
      .firstWhere((e) => e.key == key, orElse: () => JobModalityEnum.presencial);
}
