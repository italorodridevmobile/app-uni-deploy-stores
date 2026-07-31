import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/jobportal/career_interest.model.dart';
import '../../../../data/models/jobportal/career_profile.model.dart';
import '../../../../data/models/jobportal/course.model.dart';
import '../../../../data/models/jobportal/desired_position.model.dart';
import '../../../../data/models/jobportal/education.model.dart';
import '../../../../data/models/jobportal/future_opportunity_interest.model.dart';
import '../../../../data/models/jobportal/internal_job.model.dart';
import '../../../../data/models/jobportal/job_application.model.dart';
import '../../../../data/models/jobportal/job_details.model.dart';
import '../../../../data/models/jobportal/language.model.dart';
import '../../../../data/models/jobportal/professional_experience.model.dart';
import '../../../../data/models/jobportal/recommended_job.model.dart';
import '../../../../data/models/jobportal/skill.model.dart';
import '../../../../data/mocks/jobportal/jobportal_mock.datasource.dart';
import '../../../../data/repository/jobportal/job_portal.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/extensions/form_validators.dart';
import '../enums/education_status.enum.dart';
import '../enums/interest_type.enum.dart';
import '../enums/job_modality.enum.dart';
import '../enums/job_type.enum.dart';
import '../enums/language_level.enum.dart';

/// Controller único do módulo Portal de Carreira e Talentos Internos.
///
/// Segue o mesmo padrão de gerenciamento de estado já usado no restante do
/// app (GetxController + ValueNotifier/RxBool), sem introduzir nenhuma nova
/// tecnologia. Toda a comunicação com dados passa pelo [JobPortalRepository]
/// — o controller nunca acessa mocks diretamente.
class JobPortalController extends GetxController {
  final JobPortalRepository repo = JobPortalRepository();

  ProfileService get profileService => Get.find<ProfileService>();

  // ---------------------------------------------------------------------
  // Listas de apoio (mockadas, isoladas em camada própria)
  // ---------------------------------------------------------------------
  List<String> get areasInteresseSugeridas =>
      JobPortalMockDataSource.areasInteresseSugeridas;
  List<String> get cargosDesejadosSugeridos =>
      JobPortalMockDataSource.cargosDesejadosSugeridos;
  List<String> get competenciasSugeridas =>
      JobPortalMockDataSource.competenciasSugeridas;

  // ---------------------------------------------------------------------
  // Vagas
  // ---------------------------------------------------------------------
  final ValueNotifier<List<InternalJobModel>> jobs = ValueNotifier([]);
  final ValueNotifier<List<InternalJobModel>> filteredJobs = ValueNotifier([]);
  final ValueNotifier<List<RecommendedJobModel>> recommendedJobs =
      ValueNotifier([]);
  final ValueNotifier<JobDetailsModel?> selectedJobDetails = ValueNotifier(
    null,
  );

  final RxBool isLoadingJobs = false.obs;
  final RxBool isLoadingRecommendedJobs = false.obs;
  final RxBool isLoadingJobDetails = false.obs;
  final RxBool errorJobs = false.obs;
  final RxBool errorJobDetails = false.obs;

  // Busca e filtros do Portal de Vagas
  final TextEditingController editSearchCtrl = TextEditingController();
  final ValueNotifier<String?> filterArea = ValueNotifier(null);
  final ValueNotifier<String?> filterSetor = ValueNotifier(null);
  final ValueNotifier<String?> filterUnidade = ValueNotifier(null);
  final ValueNotifier<JobModalityEnum?> filterModalidade = ValueNotifier(null);
  final ValueNotifier<JobTypeEnum?> filterTipo = ValueNotifier(null);
  final ValueNotifier<bool> onlyCompatible = ValueNotifier(false);

  List<String> get availableAreas => _distinctValues(jobs.value.map((e) => e.area));
  List<String> get availableSetores =>
      _distinctValues(jobs.value.map((e) => e.setor));
  List<String> get availableUnidades =>
      _distinctValues(jobs.value.map((e) => e.unidade));

  // ---------------------------------------------------------------------
  // Perfil profissional (currículo interno)
  // ---------------------------------------------------------------------
  final ValueNotifier<CareerProfileModel?> careerProfile = ValueNotifier(
    null,
  );
  final RxBool isLoadingCareerProfile = false.obs;
  final RxBool errorCareerProfile = false.obs;
  final ValueNotifier<String?> errorPersonalDataForm = ValueNotifier(null);

  final TextEditingController editNomeCtrl = TextEditingController();
  final TextEditingController editEmailCtrl = TextEditingController();
  final TextEditingController editTelefoneCtrl = TextEditingController();
  final TextEditingController editCidadeCtrl = TextEditingController();
  final TextEditingController editEstadoCtrl = TextEditingController();
  final TextEditingController editLinkedinCtrl = TextEditingController();
  final TextEditingController editPortfolioCtrl = TextEditingController();
  final TextEditingController editGithubCtrl = TextEditingController();
  final TextEditingController editOutrosLinksCtrl = TextEditingController();
  final TextEditingController editResumoCtrl = TextEditingController();
  static const int resumoMaxLength = 600;

  bool get hasCareerProfile =>
      careerProfile.value != null && careerProfile.value!.hasPersonalDataFilled;

  // Experiência profissional
  final ValueNotifier<String?> errorExperienceForm = ValueNotifier(null);
  final TextEditingController editExpEmpresaCtrl = TextEditingController();
  final TextEditingController editExpCargoCtrl = TextEditingController();
  final TextEditingController editExpAreaCtrl = TextEditingController();
  final TextEditingController editExpAtividadesCtrl = TextEditingController();
  final TextEditingController editExpResultadosCtrl = TextEditingController();
  final ValueNotifier<DateTime?> expDataInicial = ValueNotifier(null);
  final ValueNotifier<DateTime?> expDataFinal = ValueNotifier(null);
  final ValueNotifier<bool> expTrabalhoAtualmente = ValueNotifier(false);
  String? _editingExperienceId;
  bool get isEditingExperience => _editingExperienceId != null;

  // Formação acadêmica
  final ValueNotifier<String?> errorEducationForm = ValueNotifier(null);
  final TextEditingController editEduInstituicaoCtrl = TextEditingController();
  final TextEditingController editEduCursoCtrl = TextEditingController();
  final TextEditingController editEduGrauCtrl = TextEditingController();
  final ValueNotifier<DateTime?> eduDataInicial = ValueNotifier(null);
  final ValueNotifier<DateTime?> eduDataFinal = ValueNotifier(null);
  final ValueNotifier<EducationStatusEnum> eduSituacao = ValueNotifier(
    EducationStatusEnum.emAndamento,
  );
  String? _editingEducationId;
  bool get isEditingEducation => _editingEducationId != null;

  // Cursos e certificações
  final ValueNotifier<String?> errorCourseForm = ValueNotifier(null);
  final TextEditingController editCourseNomeCtrl = TextEditingController();
  final TextEditingController editCourseInstituicaoCtrl =
      TextEditingController();
  final TextEditingController editCourseCargaHorariaCtrl =
      TextEditingController();
  final TextEditingController editCourseLinkCtrl = TextEditingController();
  final ValueNotifier<DateTime?> courseData = ValueNotifier(null);
  final ValueNotifier<bool> coursePossuiCertificado = ValueNotifier(false);
  String? _editingCourseId;
  bool get isEditingCourse => _editingCourseId != null;

  // Competências
  final TextEditingController editSkillCtrl = TextEditingController();

  // Idiomas
  final TextEditingController editIdiomaCtrl = TextEditingController();
  final ValueNotifier<LanguageLevelEnum> idiomaNivel = ValueNotifier(
    LanguageLevelEnum.basico,
  );

  // ---------------------------------------------------------------------
  // Interesses de carreira
  // ---------------------------------------------------------------------
  final ValueNotifier<CareerInterestModel?> careerInterests = ValueNotifier(
    null,
  );
  final RxBool isLoadingCareerInterests = false.obs;
  final ValueNotifier<List<String>> selectedInterestAreas = ValueNotifier([]);
  final ValueNotifier<List<DesiredPositionModel>> desiredPositions =
      ValueNotifier([]);
  final TextEditingController editDesiredPositionCtrl = TextEditingController();
  final ValueNotifier<bool> openToOpportunities = ValueNotifier(true);
  final ValueNotifier<bool> wantSuggestions = ValueNotifier(true);
  final TextEditingController editCareerGoalsCtrl = TextEditingController();

  // ---------------------------------------------------------------------
  // Candidaturas
  // ---------------------------------------------------------------------
  final ValueNotifier<List<JobApplicationModel>> applications = ValueNotifier(
    [],
  );
  final ValueNotifier<JobApplicationModel?> selectedApplication =
      ValueNotifier(null);
  final RxBool isLoadingApplications = false.obs;
  final RxBool errorApplications = false.obs;
  final RxBool isLoadingApplicationDetails = false.obs;

  final ValueNotifier<InternalJobModel?> jobPendingApplication = ValueNotifier(
    null,
  );

  // Oportunidades futuras / banco de talentos
  final ValueNotifier<List<FutureOpportunityInterestModel>>
  futureOpportunities = ValueNotifier([]);
  final RxBool isLoadingFutureOpportunities = false.obs;

  @override
  void onInit() {
    loadJobs();
    loadRecommendedJobs();
    loadCareerProfile();
    loadCareerInterests();
    loadApplications();
    loadFutureOpportunities();
    super.onInit();
  }

  @override
  void onClose() {
    editSearchCtrl.dispose();
    editNomeCtrl.dispose();
    editEmailCtrl.dispose();
    editTelefoneCtrl.dispose();
    editCidadeCtrl.dispose();
    editEstadoCtrl.dispose();
    editLinkedinCtrl.dispose();
    editPortfolioCtrl.dispose();
    editGithubCtrl.dispose();
    editOutrosLinksCtrl.dispose();
    editResumoCtrl.dispose();
    editExpEmpresaCtrl.dispose();
    editExpCargoCtrl.dispose();
    editExpAreaCtrl.dispose();
    editExpAtividadesCtrl.dispose();
    editExpResultadosCtrl.dispose();
    editEduInstituicaoCtrl.dispose();
    editEduCursoCtrl.dispose();
    editEduGrauCtrl.dispose();
    editCourseNomeCtrl.dispose();
    editCourseInstituicaoCtrl.dispose();
    editCourseCargaHorariaCtrl.dispose();
    editCourseLinkCtrl.dispose();
    editSkillCtrl.dispose();
    editIdiomaCtrl.dispose();
    editDesiredPositionCtrl.dispose();
    editCareerGoalsCtrl.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------
  // Vagas
  // ---------------------------------------------------------------------
  Future<void> loadJobs() async {
    isLoadingJobs.value = true;
    errorJobs.value = false;
    try {
      final res = await repo.getJobs();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          final list = (res.body as List)
              .map((e) => InternalJobModel.fromJson(e))
              .toList();
          jobs.value = list;
          applyFilters();
        },
        (error) {
          errorJobs.value = true;
        },
      );
    } catch (_) {
      errorJobs.value = true;
    } finally {
      isLoadingJobs.value = false;
    }
  }

  Future<void> loadRecommendedJobs() async {
    isLoadingRecommendedJobs.value = true;
    try {
      final res = await repo.getRecommendedJobs();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          recommendedJobs.value = (res.body as List)
              .map((e) => RecommendedJobModel.fromJson(e))
              .toList();
        },
        (error) {},
      );
    } catch (_) {
    } finally {
      isLoadingRecommendedJobs.value = false;
    }
  }

  Future<void> loadJobDetails(String jobId) async {
    isLoadingJobDetails.value = true;
    errorJobDetails.value = false;
    selectedJobDetails.value = null;
    try {
      final res = await repo.getJobDetails(jobId);
      await AuthStatusCode.getStatus(
        res,
        (message) {
          selectedJobDetails.value = JobDetailsModel.fromJson(res.body);
        },
        (error) {
          errorJobDetails.value = true;
        },
      );
    } catch (_) {
      errorJobDetails.value = true;
    } finally {
      isLoadingJobDetails.value = false;
    }
  }

  void searchJobs(String query) => applyFilters(query: query);

  void applyFilters({String? query}) {
    final q = (query ?? editSearchCtrl.text).toLowerCase().trim();
    final compatibleIds = recommendedJobs.value.map((e) => e.job.id).toSet();

    filteredJobs.value = jobs.value.where((job) {
      final matchesQuery =
          q.isEmpty ||
          (job.cargo ?? '').toLowerCase().contains(q) ||
          (job.area ?? '').toLowerCase().contains(q) ||
          (job.setor ?? '').toLowerCase().contains(q);

      final matchesArea = filterArea.value == null || job.area == filterArea.value;
      final matchesSetor =
          filterSetor.value == null || job.setor == filterSetor.value;
      final matchesUnidade =
          filterUnidade.value == null || job.unidade == filterUnidade.value;
      final matchesModalidade =
          filterModalidade.value == null || job.modalidade == filterModalidade.value;
      final matchesTipo =
          filterTipo.value == null || job.tipoVaga == filterTipo.value;
      final matchesCompatible =
          !onlyCompatible.value || compatibleIds.contains(job.id);

      return matchesQuery &&
          matchesArea &&
          matchesSetor &&
          matchesUnidade &&
          matchesModalidade &&
          matchesTipo &&
          matchesCompatible;
    }).toList();
  }

  void clearFilters() {
    filterArea.value = null;
    filterSetor.value = null;
    filterUnidade.value = null;
    filterModalidade.value = null;
    filterTipo.value = null;
    onlyCompatible.value = false;
    applyFilters();
  }

  bool isJobCompatible(String? jobId) =>
      recommendedJobs.value.any((e) => e.job.id == jobId);

  // ---------------------------------------------------------------------
  // Perfil profissional
  // ---------------------------------------------------------------------
  Future<void> loadCareerProfile() async {
    isLoadingCareerProfile.value = true;
    errorCareerProfile.value = false;
    try {
      final res = await repo.getCareerProfile();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            careerProfile.value = CareerProfileModel.fromJson(res.body);
            _fillPersonalDataForm(careerProfile.value!);
          } else {
            careerProfile.value = null;
            _prefillPersonalDataFromAuthenticatedProfile();
          }
        },
        (error) {
          errorCareerProfile.value = true;
        },
      );
    } catch (_) {
      errorCareerProfile.value = true;
    } finally {
      isLoadingCareerProfile.value = false;
    }
  }

  void _prefillPersonalDataFromAuthenticatedProfile() {
    final profile = profileService.dataProfile.value;
    if (profile == null) return;
    editNomeCtrl.text = profile.nomeCompleto ?? '';
    editTelefoneCtrl.text = profile.telefone ?? '';
    editCidadeCtrl.text = profile.cidade ?? '';
    editEstadoCtrl.text = profile.estado ?? '';
  }

  void _fillPersonalDataForm(CareerProfileModel profile) {
    editNomeCtrl.text = profile.nomeCompleto ?? '';
    editEmailCtrl.text = profile.email ?? '';
    editTelefoneCtrl.text = profile.telefone ?? '';
    editCidadeCtrl.text = profile.cidade ?? '';
    editEstadoCtrl.text = profile.estado ?? '';
    editLinkedinCtrl.text = profile.linkedin ?? '';
    editPortfolioCtrl.text = profile.portfolio ?? '';
    editGithubCtrl.text = profile.github ?? '';
    editOutrosLinksCtrl.text = profile.outrosLinks ?? '';
    editResumoCtrl.text = profile.resumoProfissional ?? '';
  }

  bool validatePersonalData() {
    if (!FormValidators.isRequired(editNomeCtrl.text)) {
      errorPersonalDataForm.value = 'Informe seu nome completo';
      return false;
    }
    if (!FormValidators.isValidEmail(editEmailCtrl.text)) {
      errorPersonalDataForm.value = 'Informe um e-mail válido';
      return false;
    }
    if (!FormValidators.isValidPhone(editTelefoneCtrl.text)) {
      errorPersonalDataForm.value = 'Informe um telefone válido';
      return false;
    }
    if (!FormValidators.isValidUrlOrEmpty(editLinkedinCtrl.text) ||
        !FormValidators.isValidUrlOrEmpty(editPortfolioCtrl.text) ||
        !FormValidators.isValidUrlOrEmpty(editGithubCtrl.text) ||
        !FormValidators.isValidUrlOrEmpty(editOutrosLinksCtrl.text)) {
      errorPersonalDataForm.value =
          'Informe links válidos, iniciando com http:// ou https://';
      return false;
    }
    if (!FormValidators.maxLength(editResumoCtrl.text, resumoMaxLength)) {
      errorPersonalDataForm.value =
          'Seu resumo profissional deve ter no máximo $resumoMaxLength caracteres';
      return false;
    }
    errorPersonalDataForm.value = null;
    return true;
  }

  Future<bool> saveCareerProfile() async {
    if (!validatePersonalData()) return false;

    final updated = _cloneProfile(careerProfile.value ?? CareerProfileModel())
      ..nomeCompleto = editNomeCtrl.text.trim()
      ..email = editEmailCtrl.text.trim()
      ..telefone = editTelefoneCtrl.text.trim()
      ..cidade = editCidadeCtrl.text.trim()
      ..estado = editEstadoCtrl.text.trim()
      ..linkedin = editLinkedinCtrl.text.trim()
      ..portfolio = editPortfolioCtrl.text.trim()
      ..github = editGithubCtrl.text.trim()
      ..outrosLinks = editOutrosLinksCtrl.text.trim()
      ..resumoProfissional = editResumoCtrl.text.trim();

    final res = await repo.saveCareerProfile(updated);
    var success = false;

    await AuthStatusCode.getStatus(
      res,
      (message) {
        careerProfile.value = CareerProfileModel.fromJson(res.body);
        success = true;
      },
      (error) async {
        if (Get.context != null) {
          await SnackbarAppComponent.show(Get.context!, text: error);
        }
      },
    );

    return success;
  }

  void _updateProfile(void Function(CareerProfileModel profile) mutate) {
    final updated = _cloneProfile(careerProfile.value ?? CareerProfileModel());
    mutate(updated);
    careerProfile.value = updated;
    repo.saveCareerProfile(updated);
  }

  CareerProfileModel _cloneProfile(CareerProfileModel p) {
    return CareerProfileModel(
      nomeCompleto: p.nomeCompleto,
      email: p.email,
      telefone: p.telefone,
      cidade: p.cidade,
      estado: p.estado,
      linkedin: p.linkedin,
      portfolio: p.portfolio,
      github: p.github,
      outrosLinks: p.outrosLinks,
      resumoProfissional: p.resumoProfissional,
      experiencias: p.experiencias,
      formacoes: p.formacoes,
      cursos: p.cursos,
      competencias: p.competencias,
      idiomas: p.idiomas,
    );
  }

  // Experiência profissional -------------------------------------------
  void startAddExperience() {
    _editingExperienceId = null;
    editExpEmpresaCtrl.clear();
    editExpCargoCtrl.clear();
    editExpAreaCtrl.clear();
    editExpAtividadesCtrl.clear();
    editExpResultadosCtrl.clear();
    expDataInicial.value = null;
    expDataFinal.value = null;
    expTrabalhoAtualmente.value = false;
    errorExperienceForm.value = null;
  }

  void startEditExperience(ProfessionalExperienceModel exp) {
    _editingExperienceId = exp.id;
    editExpEmpresaCtrl.text = exp.empresa;
    editExpCargoCtrl.text = exp.cargo;
    editExpAreaCtrl.text = exp.area;
    editExpAtividadesCtrl.text = exp.principaisAtividades;
    editExpResultadosCtrl.text = exp.principaisResultados ?? '';
    expDataInicial.value = DateTime.tryParse(exp.dataInicial);
    expDataFinal.value = exp.dataFinal != null
        ? DateTime.tryParse(exp.dataFinal!)
        : null;
    expTrabalhoAtualmente.value = exp.trabalhoAtualmente;
    errorExperienceForm.value = null;
  }

  void resetExperienceForm() => startAddExperience();

  bool validateExperienceForm() {
    if (!FormValidators.isRequired(editExpEmpresaCtrl.text)) {
      errorExperienceForm.value = 'Informe o nome da empresa';
      return false;
    }
    if (!FormValidators.isRequired(editExpCargoCtrl.text)) {
      errorExperienceForm.value = 'Informe o cargo';
      return false;
    }
    if (!FormValidators.isRequired(editExpAreaCtrl.text)) {
      errorExperienceForm.value = 'Informe a área';
      return false;
    }
    if (expDataInicial.value == null) {
      errorExperienceForm.value = 'Informe a data inicial';
      return false;
    }
    if (!expTrabalhoAtualmente.value && expDataFinal.value == null) {
      errorExperienceForm.value =
          'Informe a data final ou marque "Trabalho atualmente aqui"';
      return false;
    }
    if (!expTrabalhoAtualmente.value &&
        !FormValidators.isValidDateRange(
          start: expDataInicial.value,
          end: expDataFinal.value,
        )) {
      errorExperienceForm.value = 'A data final não pode ser anterior à inicial';
      return false;
    }
    if (!FormValidators.isRequired(editExpAtividadesCtrl.text)) {
      errorExperienceForm.value = 'Descreva as principais atividades';
      return false;
    }
    errorExperienceForm.value = null;
    return true;
  }

  void addExperience() => _saveExperience();

  void updateExperience() => _saveExperience();

  void _saveExperience() {
    if (!validateExperienceForm()) return;

    final id = _editingExperienceId ?? _generateId();
    final exp = ProfessionalExperienceModel(
      id: id,
      empresa: editExpEmpresaCtrl.text.trim(),
      cargo: editExpCargoCtrl.text.trim(),
      area: editExpAreaCtrl.text.trim(),
      dataInicial: _formatDate(expDataInicial.value!),
      dataFinal: expTrabalhoAtualmente.value
          ? null
          : (expDataFinal.value != null
                ? _formatDate(expDataFinal.value!)
                : null),
      trabalhoAtualmente: expTrabalhoAtualmente.value,
      principaisAtividades: editExpAtividadesCtrl.text.trim(),
      principaisResultados: editExpResultadosCtrl.text.trim().isEmpty
          ? null
          : editExpResultadosCtrl.text.trim(),
    );

    _updateProfile((p) {
      final list = [...p.experiencias];
      final index = list.indexWhere((e) => e.id == id);
      if (index != -1) {
        list[index] = exp;
      } else {
        list.insert(0, exp);
      }
      p.experiencias = list;
    });

    resetExperienceForm();
  }

  void removeExperience(String id) {
    _updateProfile((p) {
      p.experiencias = p.experiencias.where((e) => e.id != id).toList();
    });
  }

  // Formação acadêmica ---------------------------------------------------
  void startAddEducation() {
    _editingEducationId = null;
    editEduInstituicaoCtrl.clear();
    editEduCursoCtrl.clear();
    editEduGrauCtrl.clear();
    eduDataInicial.value = null;
    eduDataFinal.value = null;
    eduSituacao.value = EducationStatusEnum.emAndamento;
    errorEducationForm.value = null;
  }

  void startEditEducation(EducationModel edu) {
    _editingEducationId = edu.id;
    editEduInstituicaoCtrl.text = edu.instituicao;
    editEduCursoCtrl.text = edu.curso;
    editEduGrauCtrl.text = edu.grauFormacao;
    eduDataInicial.value = DateTime.tryParse(edu.dataInicial);
    eduDataFinal.value = edu.dataFinal != null
        ? DateTime.tryParse(edu.dataFinal!)
        : null;
    eduSituacao.value = edu.situacao;
    errorEducationForm.value = null;
  }

  void resetEducationForm() => startAddEducation();

  bool validateEducationForm() {
    if (!FormValidators.isRequired(editEduInstituicaoCtrl.text)) {
      errorEducationForm.value = 'Informe a instituição de ensino';
      return false;
    }
    if (!FormValidators.isRequired(editEduCursoCtrl.text)) {
      errorEducationForm.value = 'Informe o curso';
      return false;
    }
    if (!FormValidators.isRequired(editEduGrauCtrl.text)) {
      errorEducationForm.value = 'Informe o grau de formação';
      return false;
    }
    if (eduDataInicial.value == null) {
      errorEducationForm.value = 'Informe a data inicial';
      return false;
    }
    if (!FormValidators.isValidDateRange(
      start: eduDataInicial.value,
      end: eduDataFinal.value,
    )) {
      errorEducationForm.value = 'A data final não pode ser anterior à inicial';
      return false;
    }
    errorEducationForm.value = null;
    return true;
  }

  void addEducation() => _saveEducation();

  void updateEducation() => _saveEducation();

  void _saveEducation() {
    if (!validateEducationForm()) return;

    final id = _editingEducationId ?? _generateId();
    final edu = EducationModel(
      id: id,
      instituicao: editEduInstituicaoCtrl.text.trim(),
      curso: editEduCursoCtrl.text.trim(),
      grauFormacao: editEduGrauCtrl.text.trim(),
      dataInicial: _formatDate(eduDataInicial.value!),
      dataFinal: eduDataFinal.value != null
          ? _formatDate(eduDataFinal.value!)
          : null,
      situacao: eduSituacao.value,
    );

    _updateProfile((p) {
      final list = [...p.formacoes];
      final index = list.indexWhere((e) => e.id == id);
      if (index != -1) {
        list[index] = edu;
      } else {
        list.insert(0, edu);
      }
      p.formacoes = list;
    });

    resetEducationForm();
  }

  void removeEducation(String id) {
    _updateProfile((p) {
      p.formacoes = p.formacoes.where((e) => e.id != id).toList();
    });
  }

  // Cursos e certificações ------------------------------------------------
  void startAddCourse() {
    _editingCourseId = null;
    editCourseNomeCtrl.clear();
    editCourseInstituicaoCtrl.clear();
    editCourseCargaHorariaCtrl.clear();
    editCourseLinkCtrl.clear();
    courseData.value = null;
    coursePossuiCertificado.value = false;
    errorCourseForm.value = null;
  }

  void startEditCourse(CourseModel course) {
    _editingCourseId = course.id;
    editCourseNomeCtrl.text = course.nome;
    editCourseInstituicaoCtrl.text = course.instituicao;
    editCourseCargaHorariaCtrl.text = course.cargaHoraria?.toString() ?? '';
    editCourseLinkCtrl.text = course.link ?? '';
    courseData.value = DateTime.tryParse(course.data);
    coursePossuiCertificado.value = course.possuiCertificado;
    errorCourseForm.value = null;
  }

  void resetCourseForm() => startAddCourse();

  bool validateCourseForm() {
    if (!FormValidators.isRequired(editCourseNomeCtrl.text)) {
      errorCourseForm.value = 'Informe o nome do curso';
      return false;
    }
    if (!FormValidators.isRequired(editCourseInstituicaoCtrl.text)) {
      errorCourseForm.value = 'Informe a instituição';
      return false;
    }
    if (courseData.value == null) {
      errorCourseForm.value = 'Informe a data de conclusão';
      return false;
    }
    if (!FormValidators.isValidUrlOrEmpty(editCourseLinkCtrl.text)) {
      errorCourseForm.value =
          'Informe um link válido, iniciando com http:// ou https://';
      return false;
    }
    errorCourseForm.value = null;
    return true;
  }

  void addCourse() => _saveCourse();

  void updateCourse() => _saveCourse();

  void _saveCourse() {
    if (!validateCourseForm()) return;

    final id = _editingCourseId ?? _generateId();
    final course = CourseModel(
      id: id,
      nome: editCourseNomeCtrl.text.trim(),
      instituicao: editCourseInstituicaoCtrl.text.trim(),
      data: _formatDate(courseData.value!),
      cargaHoraria: int.tryParse(editCourseCargaHorariaCtrl.text.trim()),
      link: editCourseLinkCtrl.text.trim().isEmpty
          ? null
          : editCourseLinkCtrl.text.trim(),
      possuiCertificado: coursePossuiCertificado.value,
    );

    _updateProfile((p) {
      final list = [...p.cursos];
      final index = list.indexWhere((e) => e.id == id);
      if (index != -1) {
        list[index] = course;
      } else {
        list.insert(0, course);
      }
      p.cursos = list;
    });

    resetCourseForm();
  }

  void removeCourse(String id) {
    _updateProfile((p) {
      p.cursos = p.cursos.where((e) => e.id != id).toList();
    });
  }

  // Competências -----------------------------------------------------------
  void addSkill(String nome) {
    final trimmed = nome.trim();
    if (trimmed.isEmpty) return;

    final current = careerProfile.value?.competencias ?? [];
    final alreadyExists = current.any(
      (e) => e.nome.toLowerCase() == trimmed.toLowerCase(),
    );
    if (alreadyExists) {
      editSkillCtrl.clear();
      return;
    }

    _updateProfile((p) {
      p.competencias = [
        ...p.competencias,
        SkillModel(id: _generateId(), nome: trimmed),
      ];
    });

    editSkillCtrl.clear();
  }

  void removeSkill(String id) {
    _updateProfile((p) {
      p.competencias = p.competencias.where((e) => e.id != id).toList();
    });
  }

  // Idiomas ------------------------------------------------------------------
  void addLanguage() {
    final trimmed = editIdiomaCtrl.text.trim();
    if (trimmed.isEmpty) return;

    _updateProfile((p) {
      p.idiomas = [
        ...p.idiomas,
        LanguageModel(id: _generateId(), idioma: trimmed, nivel: idiomaNivel.value),
      ];
    });

    editIdiomaCtrl.clear();
    idiomaNivel.value = LanguageLevelEnum.basico;
  }

  void removeLanguage(String id) {
    _updateProfile((p) {
      p.idiomas = p.idiomas.where((e) => e.id != id).toList();
    });
  }

  // ---------------------------------------------------------------------
  // Interesses de carreira
  // ---------------------------------------------------------------------
  Future<void> loadCareerInterests() async {
    isLoadingCareerInterests.value = true;
    try {
      final res = await repo.getCareerInterests();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          if (res.body != null) {
            final interests = CareerInterestModel.fromJson(res.body);
            careerInterests.value = interests;
            selectedInterestAreas.value = interests.areasInteresse;
            desiredPositions.value = interests.cargosDesejados;
            openToOpportunities.value = interests.abertoOportunidadesInternas;
            wantSuggestions.value = interests.desejaReceberSugestoes;
            editCareerGoalsCtrl.text = interests.objetivosCarreira ?? '';
          }
        },
        (error) {},
      );
    } catch (_) {
    } finally {
      isLoadingCareerInterests.value = false;
    }
  }

  void toggleInterestArea(String area) {
    final list = [...selectedInterestAreas.value];
    if (list.contains(area)) {
      list.remove(area);
    } else {
      list.add(area);
    }
    selectedInterestAreas.value = list;
  }

  void addDesiredPosition(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final exists = desiredPositions.value.any(
      (e) => e.titulo.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) {
      editDesiredPositionCtrl.clear();
      return;
    }

    desiredPositions.value = [
      ...desiredPositions.value,
      DesiredPositionModel(id: _generateId(), titulo: trimmed),
    ];
    editDesiredPositionCtrl.clear();
  }

  void removeDesiredPosition(String id) {
    desiredPositions.value = desiredPositions.value
        .where((e) => e.id != id)
        .toList();
  }

  Future<bool> saveCareerInterests() async {
    final interests = CareerInterestModel(
      areasInteresse: selectedInterestAreas.value,
      cargosDesejados: desiredPositions.value,
      abertoOportunidadesInternas: openToOpportunities.value,
      desejaReceberSugestoes: wantSuggestions.value,
      objetivosCarreira: editCareerGoalsCtrl.text.trim().isEmpty
          ? null
          : editCareerGoalsCtrl.text.trim(),
    );

    final res = await repo.saveCareerInterests(interests);
    var success = false;

    await AuthStatusCode.getStatus(
      res,
      (message) {
        careerInterests.value = CareerInterestModel.fromJson(res.body);
        success = true;
      },
      (error) async {
        if (Get.context != null) {
          await SnackbarAppComponent.show(Get.context!, text: error);
        }
      },
    );

    return success;
  }

  // ---------------------------------------------------------------------
  // Candidaturas
  // ---------------------------------------------------------------------
  Future<void> loadApplications() async {
    isLoadingApplications.value = true;
    errorApplications.value = false;
    try {
      final res = await repo.getApplications();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          applications.value = (res.body as List)
              .map((e) => JobApplicationModel.fromJson(e))
              .toList();
        },
        (error) {
          errorApplications.value = true;
        },
      );
    } catch (_) {
      errorApplications.value = true;
    } finally {
      isLoadingApplications.value = false;
    }
  }

  Future<void> loadApplicationDetails(String applicationId) async {
    isLoadingApplicationDetails.value = true;
    selectedApplication.value = null;
    try {
      final res = await repo.getApplicationDetails(applicationId);
      await AuthStatusCode.getStatus(
        res,
        (message) {
          selectedApplication.value = JobApplicationModel.fromJson(res.body);
        },
        (error) {},
      );
    } catch (_) {
    } finally {
      isLoadingApplicationDetails.value = false;
    }
  }

  bool isJobApplied(String? jobId) =>
      applications.value.any((e) => e.job.id == jobId);

  /// Ponto de entrada do fluxo de candidatura, disparado pelo botão
  /// "Candidatar-se" na tela de detalhes da vaga. Direciona para a criação
  /// do perfil profissional quando ele ainda não existe, ou direto para a
  /// revisão quando o colaborador já tem currículo interno salvo.
  void applyForJob(String jobId) {
    final job =
        (selectedJobDetails.value?.job.id == jobId
            ? selectedJobDetails.value?.job
            : null) ??
        jobs.value.firstWhereOrNull((e) => e.id == jobId);

    if (job == null) return;

    jobPendingApplication.value = job;

    if (!hasCareerProfile) {
      Get.toNamed(RoutesApp.JOBPORTAL_PROFILE_PERSONAL_FORM);
    } else {
      Get.toNamed(RoutesApp.JOBPORTAL_APPLICATION_REVIEW);
    }
  }

  /// Confirma o envio da candidatura após a revisão do perfil profissional.
  Future<void> confirmApplication() async {
    final job = jobPendingApplication.value;
    if (job?.id == null) return;

    final res = await repo.applyForJob(job!.id!);

    await AuthStatusCode.getStatus(
      res,
      (message) {
        loadApplications();
        jobPendingApplication.value = null;
        Get.offNamed(RoutesApp.JOBPORTAL_APPLICATION_SUCCESS);
      },
      (error) async {
        if (Get.context != null) {
          await SnackbarAppComponent.show(Get.context!, text: error);
        }
      },
    );
  }

  // ---------------------------------------------------------------------
  // Interesse em futuras oportunidades / banco de talentos
  // ---------------------------------------------------------------------
  Future<void> loadFutureOpportunities() async {
    isLoadingFutureOpportunities.value = true;
    try {
      final res = await repo.getFutureOpportunities();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          futureOpportunities.value = (res.body as List)
              .map((e) => FutureOpportunityInterestModel.fromJson(e))
              .toList();
        },
        (error) {},
      );
    } catch (_) {
    } finally {
      isLoadingFutureOpportunities.value = false;
    }
  }

  bool hasInterestInJob(String? jobId) =>
      futureOpportunities.value.any((e) => e.jobId == jobId);

  bool hasInterestInArea(String area) => futureOpportunities.value.any(
    (e) => e.tipo == InterestTypeEnum.area && e.area == area,
  );

  Future<void> expressInterestInJob(String jobId) async {
    final res = await repo.expressInterestInJob(jobId);
    await AuthStatusCode.getStatus(
      res,
      (message) async {
        await loadFutureOpportunities();
        if (Get.context != null) {
          await SnackbarAppComponent.show(
            Get.context!,
            text: 'Você demonstrou interesse nesta vaga.',
          );
        }
      },
      (error) async {
        if (Get.context != null) {
          await SnackbarAppComponent.show(Get.context!, text: error);
        }
      },
    );
  }

  Future<void> expressInterestInCareerArea(String area) async {
    final res = await repo.expressInterestInCareerArea(area);
    await AuthStatusCode.getStatus(
      res,
      (message) async {
        await loadFutureOpportunities();
        if (Get.context != null) {
          await SnackbarAppComponent.show(
            Get.context!,
            text: 'Você demonstrou interesse na área de $area.',
          );
        }
      },
      (error) async {
        if (Get.context != null) {
          await SnackbarAppComponent.show(Get.context!, text: error);
        }
      },
    );
  }

  Future<void> removeFutureOpportunityInterest(String id) async {
    final res = await repo.removeFutureOpportunity(id);
    await AuthStatusCode.getStatus(
      res,
      (message) {
        futureOpportunities.value = futureOpportunities.value
            .where((e) => e.id != id)
            .toList();
      },
      (error) {},
    );
  }

  // ---------------------------------------------------------------------
  // Indicadores do hub "Minha Carreira"
  // ---------------------------------------------------------------------
  int get openJobsCount => jobs.value.where((e) => e.aberta).length;

  int get compatibleJobsCount => recommendedJobs.value.length;

  int get applicationsInProgressCount =>
      applications.value.where((e) => !e.status.isFinal).length;

  int get profileCompletionPercentage =>
      careerProfile.value?.completionPercentage ?? 0;

  // ---------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------
  List<String> _distinctValues(Iterable<String?> values) {
    final list = values.whereType<String>().where((e) => e.isNotEmpty).toSet().toList();
    list.sort();
    return list;
  }

  String _generateId() => DateTime.now().microsecondsSinceEpoch.toString();

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
