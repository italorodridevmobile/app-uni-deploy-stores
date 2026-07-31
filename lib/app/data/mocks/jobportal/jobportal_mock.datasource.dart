import 'package:get/get.dart';

import '../../../modules/collaborator/jobportal/enums/application_status.enum.dart';
import '../../../modules/collaborator/jobportal/enums/interest_type.enum.dart';
import '../../../modules/collaborator/jobportal/enums/job_modality.enum.dart';
import '../../../modules/collaborator/jobportal/enums/job_type.enum.dart';
import '../../models/jobportal/application_timeline.model.dart';
import '../../models/jobportal/career_interest.model.dart';
import '../../models/jobportal/career_profile.model.dart';
import '../../models/jobportal/future_opportunity_interest.model.dart';
import '../../models/jobportal/internal_job.model.dart';
import '../../models/jobportal/job_application.model.dart';
import '../../models/jobportal/job_details.model.dart';
import '../../models/jobportal/recommended_job.model.dart';

/// Camada isolada de dados mockados do Portal de Carreira e Talentos Internos.
///
/// Nenhum Widget ou Controller deve conhecer o formato/origem dos dados aqui
/// dentro: tudo é exposto como [Response] (igual a um repositório real),
/// para que o [JobPortalRepository] só precise trocar a implementação de
/// cada método por uma chamada [ApiProvider] quando o backend existir.
class JobPortalMockDataSource {
  static const _latency = Duration(milliseconds: 500);

  // ---------------------------------------------------------------------
  // Listas de apoio para formulários (não devem ser hardcoded nas telas).
  // ---------------------------------------------------------------------
  static const List<String> areasInteresseSugeridas = [
    'Assistencial',
    'Auditoria',
    'Qualidade',
    'Gestão',
    'Tecnologia',
    'Administrativo',
    'Financeiro',
    'Comercial',
    'Atendimento',
    'Recursos Humanos',
    'Dados',
    'Inovação',
  ];

  static const List<String> cargosDesejadosSugeridos = [
    'Analista de Auditoria',
    'Coordenador de Enfermagem',
    'Analista de Qualidade',
    'Gestor',
    'Desenvolvedor',
    'Analista Administrativo',
  ];

  static const List<String> competenciasSugeridas = [
    'Enfermagem',
    'Auditoria',
    'Gestão hospitalar',
    'Excel',
    'Python',
    'Flutter',
    'Liderança',
    'Gestão de equipes',
    'Comunicação',
    'Atendimento',
    'Gestão de projetos',
  ];

  // ---------------------------------------------------------------------
  // Estado em memória (simula persistência durante a sessão do app).
  // ---------------------------------------------------------------------
  static final List<InternalJobModel> _jobs = _buildJobs();
  static final Map<String, JobDetailsModel> _jobDetails = _buildJobDetails();
  static final List<RecommendedJobModel> _recommendedJobs =
      _buildRecommendedJobs();
  static final List<JobApplicationModel> _applications = _buildApplications();
  static final List<FutureOpportunityInterestModel> _futureOpportunities = [];

  static CareerProfileModel? _careerProfile;
  static CareerInterestModel? _careerInterests;

  // ---------------------------------------------------------------------
  // Vagas
  // ---------------------------------------------------------------------
  static Future<Response> getJobs() async {
    await Future.delayed(_latency);
    return Response(
      statusCode: 200,
      body: _jobs.map((e) => e.toJson()).toList(),
    );
  }

  static Future<Response> getRecommendedJobs() async {
    await Future.delayed(_latency);
    return Response(
      statusCode: 200,
      body: _recommendedJobs.map((e) => e.toJson()).toList(),
    );
  }

  static Future<Response> getJobDetails(String jobId) async {
    await Future.delayed(_latency);
    final details = _jobDetails[jobId];

    if (details == null) {
      return const Response(
        statusCode: 404,
        body: {'message': 'Vaga não encontrada ou não está mais disponível.'},
      );
    }

    return Response(statusCode: 200, body: details.toJson());
  }

  // ---------------------------------------------------------------------
  // Perfil profissional
  // ---------------------------------------------------------------------
  static Future<Response> getCareerProfile() async {
    await Future.delayed(_latency);
    return Response(statusCode: 200, body: _careerProfile?.toJson());
  }

  static Future<Response> saveCareerProfile(CareerProfileModel profile) async {
    await Future.delayed(_latency);
    _careerProfile = profile;
    return Response(statusCode: 200, body: _careerProfile!.toJson());
  }

  // ---------------------------------------------------------------------
  // Interesses de carreira
  // ---------------------------------------------------------------------
  static Future<Response> getCareerInterests() async {
    await Future.delayed(_latency);
    return Response(statusCode: 200, body: _careerInterests?.toJson());
  }

  static Future<Response> saveCareerInterests(
    CareerInterestModel interests,
  ) async {
    await Future.delayed(_latency);
    _careerInterests = interests;
    return Response(statusCode: 200, body: _careerInterests!.toJson());
  }

  // ---------------------------------------------------------------------
  // Candidaturas
  // ---------------------------------------------------------------------
  static Future<Response> getApplications() async {
    await Future.delayed(_latency);
    return Response(
      statusCode: 200,
      body: _applications.map((e) => e.toJson()).toList(),
    );
  }

  static Future<Response> getApplicationDetails(String applicationId) async {
    await Future.delayed(_latency);
    final application = _applications.firstWhereOrNull(
      (e) => e.id == applicationId,
    );

    if (application == null) {
      return const Response(
        statusCode: 404,
        body: {'message': 'Candidatura não encontrada.'},
      );
    }

    return Response(statusCode: 200, body: application.toJson());
  }

  static Future<Response> applyForJob(String jobId) async {
    await Future.delayed(_latency);

    final job = _jobs.firstWhereOrNull((e) => e.id == jobId);
    if (job == null) {
      return const Response(
        statusCode: 404,
        body: {'message': 'Vaga não encontrada.'},
      );
    }

    final alreadyApplied = _applications.any((e) => e.job.id == jobId);
    if (alreadyApplied) {
      return const Response(
        statusCode: 409,
        body: {'message': 'Você já se candidatou a esta vaga.'},
      );
    }

    final now = DateTime.now();
    final today = _formatDate(now);

    final application = JobApplicationModel(
      id: _generateId(),
      job: job,
      dataCandidatura: today,
      status: ApplicationStatusEnum.enviada,
      curriculoEnviadoResumo: 'Perfil profissional enviado em $today',
      timeline: [
        ApplicationTimelineModel(
          status: ApplicationStatusEnum.enviada,
          data: today,
        ),
      ],
    );

    _applications.insert(0, application);

    return Response(statusCode: 201, body: application.toJson());
  }

  // ---------------------------------------------------------------------
  // Interesse em futuras oportunidades / banco de talentos
  // ---------------------------------------------------------------------
  static Future<Response> getFutureOpportunities() async {
    await Future.delayed(_latency);
    return Response(
      statusCode: 200,
      body: _futureOpportunities.map((e) => e.toJson()).toList(),
    );
  }

  static Future<Response> expressInterestInJob(String jobId) async {
    await Future.delayed(_latency);

    final job = _jobs.firstWhereOrNull((e) => e.id == jobId);
    if (job == null) {
      return const Response(
        statusCode: 404,
        body: {'message': 'Vaga não encontrada.'},
      );
    }

    final alreadyExists = _futureOpportunities.any((e) => e.jobId == jobId);
    if (alreadyExists) {
      return Response(
        statusCode: 200,
        body: _futureOpportunities
            .firstWhere((e) => e.jobId == jobId)
            .toJson(),
      );
    }

    final interest = FutureOpportunityInterestModel(
      id: _generateId(),
      tipo: InterestTypeEnum.vaga,
      titulo: job.cargo ?? '',
      area: job.area,
      jobId: job.id,
      data: _formatDate(DateTime.now()),
    );

    _futureOpportunities.insert(0, interest);

    return Response(statusCode: 201, body: interest.toJson());
  }

  static Future<Response> expressInterestInCareerArea(String area) async {
    await Future.delayed(_latency);

    final alreadyExists = _futureOpportunities.any(
      (e) => e.tipo == InterestTypeEnum.area && e.area == area,
    );
    if (alreadyExists) {
      return Response(
        statusCode: 200,
        body: _futureOpportunities
            .firstWhere((e) => e.tipo == InterestTypeEnum.area && e.area == area)
            .toJson(),
      );
    }

    final interest = FutureOpportunityInterestModel(
      id: _generateId(),
      tipo: InterestTypeEnum.area,
      titulo: area,
      area: area,
      data: _formatDate(DateTime.now()),
    );

    _futureOpportunities.insert(0, interest);

    return Response(statusCode: 201, body: interest.toJson());
  }

  static Future<Response> removeFutureOpportunity(String id) async {
    await Future.delayed(_latency);
    _futureOpportunities.removeWhere((e) => e.id == id);
    return const Response(statusCode: 200, body: {});
  }

  // ---------------------------------------------------------------------
  // Helpers internos
  // ---------------------------------------------------------------------
  static String _generateId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static List<InternalJobModel> _buildJobs() {
    return [
      InternalJobModel(
        id: 'vaga-001',
        cargo: 'Coordenador(a) de Enfermagem',
        area: 'Assistencial',
        setor: 'Enfermagem',
        unidade: 'Hospital Unimed João Pessoa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.presencial,
        tipoVaga: JobTypeEnum.efetivo,
        dataPublicacao: '2026-07-10',
        prazoCandidatura: '2026-08-15',
        descricaoResumida:
            'Coordenar a equipe de enfermagem assistencial, garantindo a qualidade do cuidado e o cumprimento dos protocolos.',
        principaisRequisitos: [
          'Graduação em Enfermagem',
          'COREN ativo',
          'Experiência em gestão de equipes',
        ],
      ),
      InternalJobModel(
        id: 'vaga-002',
        cargo: 'Analista de Auditoria',
        area: 'Auditoria',
        setor: 'Auditoria Médica',
        unidade: 'Sede Administrativa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.hibrido,
        tipoVaga: JobTypeEnum.efetivo,
        dataPublicacao: '2026-07-12',
        prazoCandidatura: '2026-08-10',
        descricaoResumida:
            'Realizar auditoria de contas médicas e hospitalares, identificando glosas e inconsistências.',
        principaisRequisitos: [
          'Graduação em Enfermagem, Farmácia ou áreas da saúde',
          'Conhecimento em auditoria de contas médicas',
          'Excel intermediário',
        ],
      ),
      InternalJobModel(
        id: 'vaga-003',
        cargo: 'Analista de Qualidade',
        area: 'Qualidade',
        setor: 'Gestão da Qualidade',
        unidade: 'Sede Administrativa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.presencial,
        tipoVaga: JobTypeEnum.efetivo,
        dataPublicacao: '2026-07-08',
        prazoCandidatura: '2026-08-05',
        descricaoResumida:
            'Apoiar a implantação e manutenção de processos de acreditação e melhoria contínua.',
        principaisRequisitos: [
          'Graduação em áreas da saúde ou gestão',
          'Conhecimento em acreditação hospitalar',
          'Perfil analítico',
        ],
      ),
      InternalJobModel(
        id: 'vaga-004',
        cargo: 'Desenvolvedor(a) Flutter',
        area: 'Tecnologia',
        setor: 'TI',
        unidade: 'Sede Administrativa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.remoto,
        tipoVaga: JobTypeEnum.efetivo,
        dataPublicacao: '2026-07-15',
        prazoCandidatura: '2026-08-20',
        descricaoResumida:
            'Desenvolver e manter os aplicativos móveis da Unimed João Pessoa.',
        principaisRequisitos: [
          'Experiência com Flutter/Dart',
          'Conhecimento em consumo de APIs REST',
          'Desejável experiência com GetX',
        ],
      ),
      InternalJobModel(
        id: 'vaga-005',
        cargo: 'Analista Administrativo',
        area: 'Administrativo',
        setor: 'Administrativo',
        unidade: 'Hospital Unimed João Pessoa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.presencial,
        tipoVaga: JobTypeEnum.efetivo,
        dataPublicacao: '2026-07-05',
        prazoCandidatura: '2026-07-31',
        descricaoResumida:
            'Apoiar rotinas administrativas do hospital, incluindo controle de documentos e atendimento interno.',
        principaisRequisitos: [
          'Ensino médio completo',
          'Pacote Office intermediário',
          'Boa comunicação',
        ],
      ),
      InternalJobModel(
        id: 'vaga-006',
        cargo: 'Analista Financeiro',
        area: 'Financeiro',
        setor: 'Financeiro',
        unidade: 'Sede Administrativa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.hibrido,
        tipoVaga: JobTypeEnum.efetivo,
        dataPublicacao: '2026-07-14',
        prazoCandidatura: '2026-08-12',
        descricaoResumida:
            'Apoiar rotinas de contas a pagar/receber e conciliações financeiras.',
        principaisRequisitos: [
          'Graduação em Ciências Contábeis, Administração ou Economia',
          'Excel avançado',
        ],
      ),
      InternalJobModel(
        id: 'vaga-007',
        cargo: 'Analista de Recursos Humanos',
        area: 'Recursos Humanos',
        setor: 'Gestão de Pessoas',
        unidade: 'Sede Administrativa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.presencial,
        tipoVaga: JobTypeEnum.efetivo,
        dataPublicacao: '2026-07-11',
        prazoCandidatura: '2026-08-08',
        descricaoResumida:
            'Atuar em recrutamento interno, treinamento e desenvolvimento de colaboradores.',
        principaisRequisitos: [
          'Graduação em Psicologia, Administração ou Gestão de RH',
          'Experiência com recrutamento e seleção',
        ],
      ),
      InternalJobModel(
        id: 'vaga-008',
        cargo: 'Enfermeiro(a) Assistencial',
        area: 'Assistencial',
        setor: 'Enfermagem',
        unidade: 'Hospital Unimed João Pessoa',
        local: 'João Pessoa - PB',
        modalidade: JobModalityEnum.presencial,
        tipoVaga: JobTypeEnum.temporario,
        dataPublicacao: '2026-06-20',
        prazoCandidatura: '2026-07-05',
        descricaoResumida:
            'Prestar assistência de enfermagem direta aos pacientes internados.',
        principaisRequisitos: ['Graduação em Enfermagem', 'COREN ativo'],
        aberta: false,
      ),
    ];
  }

  static Map<String, JobDetailsModel> _buildJobDetails() {
    final jobsById = {for (final job in _jobs) job.id!: job};

    return {
      'vaga-001': JobDetailsModel(
        job: jobsById['vaga-001']!,
        jornada: '40 horas semanais',
        descricaoCompleta:
            'Responsável por coordenar a equipe de enfermagem assistencial do hospital, garantindo a qualidade do cuidado prestado, o cumprimento dos protocolos institucionais e o desenvolvimento contínuo da equipe.',
        responsabilidades: [
          'Coordenar escalas e distribuição da equipe de enfermagem',
          'Garantir cumprimento de protocolos assistenciais',
          'Acompanhar indicadores de qualidade assistencial',
          'Apoiar o desenvolvimento e treinamento da equipe',
        ],
        requisitosObrigatorios: [
          'Graduação em Enfermagem',
          'COREN ativo',
          'Experiência mínima de 2 anos em gestão de equipes',
        ],
        requisitosDesejaveis: [
          'Pós-graduação em gestão hospitalar',
          'Vivência em processos de acreditação',
        ],
        formacaoNecessaria: 'Graduação em Enfermagem',
        competenciasDesejadas: [
          'Liderança',
          'Gestão de equipes',
          'Gestão hospitalar',
          'Comunicação',
        ],
        informacoesAdicionais:
            'Vaga com atuação em regime de plantão, incluindo finais de semana em escala.',
      ),
      'vaga-002': JobDetailsModel(
        job: jobsById['vaga-002']!,
        jornada: '40 horas semanais',
        descricaoCompleta:
            'Responsável pela análise de contas médicas e hospitalares, identificando glosas, inconsistências e oportunidades de melhoria nos processos assistenciais.',
        responsabilidades: [
          'Auditar contas médicas e hospitalares',
          'Identificar glosas e inconsistências',
          'Elaborar relatórios de auditoria',
        ],
        requisitosObrigatorios: [
          'Graduação em Enfermagem, Farmácia ou áreas da saúde',
          'Conhecimento em auditoria de contas médicas',
        ],
        requisitosDesejaveis: ['Experiência prévia em operadoras de saúde'],
        formacaoNecessaria: 'Graduação em área da saúde',
        competenciasDesejadas: ['Auditoria', 'Excel', 'Atendimento'],
        informacoesAdicionais: 'Modelo híbrido: 3 dias presenciais por semana.',
      ),
      'vaga-003': JobDetailsModel(
        job: jobsById['vaga-003']!,
        jornada: '40 horas semanais',
        descricaoCompleta:
            'Responsável por apoiar a implantação e manutenção de processos de acreditação hospitalar e melhoria contínua da qualidade assistencial.',
        responsabilidades: [
          'Acompanhar indicadores de qualidade',
          'Apoiar auditorias internas de acreditação',
          'Propor planos de ação para não conformidades',
        ],
        requisitosObrigatorios: [
          'Graduação em áreas da saúde ou gestão',
          'Conhecimento em acreditação hospitalar',
        ],
        requisitosDesejaveis: ['Certificação em gestão da qualidade'],
        formacaoNecessaria: 'Graduação em área da saúde ou gestão',
        competenciasDesejadas: ['Gestão de projetos', 'Comunicação'],
        informacoesAdicionais: null,
      ),
      'vaga-004': JobDetailsModel(
        job: jobsById['vaga-004']!,
        jornada: '40 horas semanais',
        descricaoCompleta:
            'Responsável por desenvolver, manter e evoluir os aplicativos móveis institucionais da Unimed João Pessoa.',
        responsabilidades: [
          'Desenvolver novas funcionalidades no app',
          'Corrigir bugs e manter a qualidade do código',
          'Participar de decisões de arquitetura mobile',
        ],
        requisitosObrigatorios: [
          'Experiência com Flutter/Dart',
          'Conhecimento em consumo de APIs REST',
        ],
        requisitosDesejaveis: [
          'Experiência com GetX',
          'Conhecimento em publicação nas lojas (Play Store/App Store)',
        ],
        formacaoNecessaria: 'Graduação em Ciência da Computação ou áreas afins (desejável)',
        competenciasDesejadas: ['Flutter', 'Python', 'Gestão de projetos'],
        informacoesAdicionais: 'Vaga 100% remota, com encontros presenciais trimestrais.',
      ),
      'vaga-005': JobDetailsModel(
        job: jobsById['vaga-005']!,
        jornada: '40 horas semanais',
        descricaoCompleta:
            'Responsável por apoiar rotinas administrativas do hospital, incluindo controle de documentos, agendamentos e atendimento interno.',
        responsabilidades: [
          'Organizar e arquivar documentos administrativos',
          'Apoiar agendamentos e rotinas internas',
          'Atender solicitações de outros setores',
        ],
        requisitosObrigatorios: ['Ensino médio completo', 'Pacote Office intermediário'],
        requisitosDesejaveis: ['Experiência em ambiente hospitalar'],
        formacaoNecessaria: 'Ensino médio completo',
        competenciasDesejadas: ['Comunicação', 'Atendimento'],
        informacoesAdicionais: null,
      ),
      'vaga-006': JobDetailsModel(
        job: jobsById['vaga-006']!,
        jornada: '40 horas semanais',
        descricaoCompleta:
            'Responsável por rotinas de contas a pagar, contas a receber e conciliações financeiras da instituição.',
        responsabilidades: [
          'Processar pagamentos e recebimentos',
          'Realizar conciliações bancárias',
          'Apoiar o fechamento financeiro mensal',
        ],
        requisitosObrigatorios: [
          'Graduação em Ciências Contábeis, Administração ou Economia',
          'Excel avançado',
        ],
        requisitosDesejaveis: ['Experiência com sistemas ERP'],
        formacaoNecessaria: 'Graduação em Ciências Contábeis, Administração ou Economia',
        competenciasDesejadas: ['Excel', 'Gestão de projetos'],
        informacoesAdicionais: 'Modelo híbrido: 2 dias remotos por semana.',
      ),
      'vaga-007': JobDetailsModel(
        job: jobsById['vaga-007']!,
        jornada: '40 horas semanais',
        descricaoCompleta:
            'Responsável por processos de recrutamento interno, treinamento e desenvolvimento de colaboradores.',
        responsabilidades: [
          'Conduzir processos seletivos internos e externos',
          'Apoiar ações de treinamento e desenvolvimento',
          'Acompanhar indicadores de RH',
        ],
        requisitosObrigatorios: [
          'Graduação em Psicologia, Administração ou Gestão de RH',
          'Experiência com recrutamento e seleção',
        ],
        requisitosDesejaveis: ['Vivência com programas de banco de talentos'],
        formacaoNecessaria: 'Graduação em Psicologia, Administração ou Gestão de RH',
        competenciasDesejadas: ['Comunicação', 'Gestão de projetos', 'Liderança'],
        informacoesAdicionais: null,
      ),
      'vaga-008': JobDetailsModel(
        job: jobsById['vaga-008']!,
        jornada: '36 horas semanais (plantão)',
        descricaoCompleta:
            'Responsável por prestar assistência de enfermagem direta aos pacientes internados, seguindo os protocolos assistenciais da instituição.',
        responsabilidades: [
          'Prestar cuidados diretos de enfermagem',
          'Registrar evolução dos pacientes',
          'Seguir protocolos assistenciais',
        ],
        requisitosObrigatorios: ['Graduação em Enfermagem', 'COREN ativo'],
        requisitosDesejaveis: ['Experiência em unidade de internação'],
        formacaoNecessaria: 'Graduação em Enfermagem',
        competenciasDesejadas: ['Enfermagem', 'Atendimento'],
        informacoesAdicionais: 'Vaga temporária com possibilidade de efetivação.',
      ),
    };
  }

  static List<RecommendedJobModel> _buildRecommendedJobs() {
    final jobsById = {for (final job in _jobs) job.id!: job};

    return [
      RecommendedJobModel(
        job: jobsById['vaga-001']!,
        matchPercentage: 87,
        compatibilityReason:
            'Encontramos competências no seu perfil relacionadas a Enfermagem e Gestão de equipes.',
      ),
      RecommendedJobModel(
        job: jobsById['vaga-004']!,
        matchPercentage: 72,
        compatibilityReason:
            'Encontramos competências no seu perfil relacionadas a Flutter e Gestão de projetos.',
      ),
      RecommendedJobModel(
        job: jobsById['vaga-003']!,
        matchPercentage: 65,
        compatibilityReason:
            'Seu interesse na área de Qualidade é compatível com esta oportunidade.',
      ),
    ];
  }

  static List<JobApplicationModel> _buildApplications() {
    final jobsById = {for (final job in _jobs) job.id!: job};

    return [
      JobApplicationModel(
        id: 'candidatura-demo-001',
        job: jobsById['vaga-001']!,
        dataCandidatura: '2026-07-20',
        status: ApplicationStatusEnum.entrevista,
        curriculoEnviadoResumo: 'Perfil profissional enviado em 2026-07-20',
        timeline: [
          ApplicationTimelineModel(
            status: ApplicationStatusEnum.enviada,
            data: '2026-07-20',
          ),
          ApplicationTimelineModel(
            status: ApplicationStatusEnum.recebidaRH,
            data: '2026-07-20',
          ),
          ApplicationTimelineModel(
            status: ApplicationStatusEnum.emAnalise,
            data: '2026-07-21',
          ),
          ApplicationTimelineModel(
            status: ApplicationStatusEnum.entrevista,
            data: '2026-07-25',
            descricao: 'Entrevista agendada com a Gestão de Pessoas.',
          ),
        ],
      ),
    ];
  }
}
