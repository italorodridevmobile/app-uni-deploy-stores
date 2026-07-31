enum EducationStatusEnum {
  emAndamento('EM_ANDAMENTO', 'Em andamento'),
  concluido('CONCLUIDO', 'Concluído'),
  trancado('TRANCADO', 'Trancado');

  final String key;
  final String label;

  const EducationStatusEnum(this.key, this.label);

  static EducationStatusEnum fromKey(String key) => EducationStatusEnum.values
      .firstWhere((e) => e.key == key, orElse: () => EducationStatusEnum.concluido);
}
