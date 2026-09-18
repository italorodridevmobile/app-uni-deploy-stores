enum EducationStatusEnum {
  emAndamento('IN_PROGRESS', 'Em andamento'),
  concluido('COMPLETED', 'Concluído'),
  trancado('INTERRUPTED', 'Trancado');

  final String key;
  final String label;

  const EducationStatusEnum(this.key, this.label);

  static EducationStatusEnum fromKey(String key) => EducationStatusEnum.values
      .firstWhere((e) => e.key == key, orElse: () => EducationStatusEnum.concluido);
}
