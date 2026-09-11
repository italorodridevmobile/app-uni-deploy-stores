enum FeedbackReasonEnum {
  experienciaInsuficiente(
    'EXPERIENCE',
    'Experiência específica insuficiente',
  ),
  formacaoNecessaria('EDUCATION', 'Formação necessária'),
  competenciaTecnica('TECHNICAL_SKILL', 'Competência técnica insuficiente'),
  competenciaComportamental(
    'BEHAVIORAL_SKILL',
    'Competência comportamental insuficiente',
  ),
  outroCandidatoAderente(
    'ANOTHER_CANDIDATE',
    'Outro candidato apresentou maior aderência',
  ),
  vagaCancelada('JOB_CANCELLED', 'Vaga cancelada'),
  outro('OTHER', 'Outro');

  final String key;
  final String label;

  const FeedbackReasonEnum(this.key, this.label);

  static FeedbackReasonEnum fromKey(String key) => FeedbackReasonEnum.values
      .firstWhere((e) => e.key == key, orElse: () => FeedbackReasonEnum.outro);
}
