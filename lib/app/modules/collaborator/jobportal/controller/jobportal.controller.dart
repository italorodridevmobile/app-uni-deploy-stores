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
import '../../../../data/models/jobportal/talent.model.dart';
import '../../../../data/repository/jobportal/job_portal.repository.dart';
import '../../../../data/utils/statuscode_validator.dart';
import '../../../../routers/app_routers.dart';
import '../../../../services/profile.service.dart';
import '../../../utils/components/alerts/snackbar_app.component.dart';
import '../../../utils/extensions/form_validators.dart';
import '../constants/jobportal_suggestions.dart';
import '../enums/education_status.enum.dart';
import '../enums/interest_type.enum.dart';
import '../enums/job_modality.enum.dart';
import '../enums/job_type.enum.dart';
import '../enums/language_level.enum.dart';

class JobPortalController extends GetxController {
  final JobPortalRepository repo = JobPortalRepository();

  ProfileService get profileService => Get.find<ProfileService>();

  final ValueNotifier<List<String>> interestAreaOptions = ValueNotifier(
    JobPortalSuggestions.areasInteresse,
  );
  final ValueNotifier<List<String>> desiredPositionOptions = ValueNotifier(
    JobPortalSuggestions.cargosDesejados,
  );
  final ValueNotifier<List<String>> skillOptions = ValueNotifier(
    JobPortalSuggestions.competencias,
  );

  List<String> get areasInteresseSugeridas => interestAreaOptions.value;
  List<String> get cargosDesejadosSugeridos => desiredPositionOptions.value;
  List<String> get competenciasSugeridas => skillOptions.value;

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

  final TextEditingController editSearchCtrl = TextEditingController();
  final ValueNotifier<String?> filterArea = ValueNotifier(null);
  final ValueNotifier<String?> filterSetor = ValueNotifier(null);
  final ValueNotifier<String?> filterUnidade = ValueNotifier(null);
  final ValueNotifier<JobModalityEnum?> filterModalidade = ValueNotifier(null);
  final ValueNotifier<JobTypeEnum?> filterTipo = ValueNotifier(null);
  final ValueNotifier<bool> onlyCompatible = ValueNotifier(false);

  List<String> get availableAreas =>
      _distinctValues(jobs.value.map((e) => e.area));
  List<String> get availableSetores =>
      _distinctValues(jobs.value.map((e) => e.setor));
  List<String> get availableUnidades =>
      _distinctValues(jobs.value.map((e) => e.unidade));

  final ValueNotifier<CareerProfileModel?> careerProfile = ValueNotifier(null);
  final RxBool isLoadingCareerProfile = false.obs;
  final RxBool errorCareerProfile = false.obs;
  final RxBool isSavingProfile = false.obs;
  final RxBool isSavingExperience = false.obs;
  final RxBool isSavingEducation = false.obs;
  final RxBool isSavingCourse = false.obs;
  final RxBool isSavingSkill = false.obs;
  final RxBool isSavingLanguage = false.obs;
  final RxBool isSavingInterests = false.obs;
  final RxBool isConfirmingApplication = false.obs;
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

  /// Bloqueia o acesso às demais seções (experiências, formações, cursos,
  /// competências, idiomas, interesses de carreira etc.) até que os dados
  /// pessoais do currículo interno tenham sido preenchidos. Retorna `true`
  /// quando o acesso é permitido; caso contrário, redireciona o usuário para
  /// o formulário de dados pessoais e retorna `false`.
  bool ensureCareerProfileCompleted() {
    if (hasCareerProfile) return true;

    if (Get.context != null) {
      SnackbarAppComponent.show(
        Get.context!,
        text: 'Preencha primeiro os dados do seu currículo para continuar.',
      );
    }
    Get.toNamed(RoutesApp.JOBPORTAL_PROFILE_PERSONAL_FORM);
    return false;
  }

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

  final TextEditingController editSkillCtrl = TextEditingController();

  final TextEditingController editIdiomaCtrl = TextEditingController();
  final ValueNotifier<LanguageLevelEnum> idiomaNivel = ValueNotifier(
    LanguageLevelEnum.basico,
  );

  final ValueNotifier<CareerInterestModel?> careerInterests = ValueNotifier(
    null,
  );
  final RxBool isLoadingCareerInterests = false.obs;
  final ValueNotifier<List<String>> selectedInterestAreas = ValueNotifier([]);
  final ValueNotifier<List<DesiredPositionModel>> desiredPositions =
      ValueNotifier([]);
  final ValueNotifier<bool> openToOpportunities = ValueNotifier(true);
  final ValueNotifier<bool> wantSuggestions = ValueNotifier(true);
  final TextEditingController editCareerGoalsCtrl = TextEditingController();

  final ValueNotifier<List<JobApplicationModel>> applications = ValueNotifier(
    [],
  );
  final ValueNotifier<JobApplicationModel?> selectedApplication = ValueNotifier(
    null,
  );
  final RxBool isLoadingApplications = false.obs;
  final RxBool errorApplications = false.obs;
  final RxBool isLoadingApplicationDetails = false.obs;

  final ValueNotifier<InternalJobModel?> jobPendingApplication = ValueNotifier(
    null,
  );

  final ValueNotifier<List<FutureOpportunityInterestModel>>
  futureOpportunities = ValueNotifier([]);
  final RxBool isLoadingFutureOpportunities = false.obs;

  /// Talentos interessados na área do coordenador logado. Quem é
  /// coordenador (e qual a área) é decidido pelo backend.
  final ValueNotifier<CoordinatorTalentsModel> coordinatorTalents =
      ValueNotifier(CoordinatorTalentsModel());
  final ValueNotifier<String?> selectedCoordinatorArea = ValueNotifier(null);
  final RxBool isLoadingCoordinatorTalents = false.obs;
  final ValueNotifier<TalentCurriculumModel?> selectedTalentCurriculum =
      ValueNotifier(null);
  final RxBool isLoadingTalentCurriculum = false.obs;
  final RxBool errorTalentCurriculum = false.obs;
  final RxBool errorCoordinatorTalents = false.obs;

  @override
  void onInit() {
    loadJobs();
    loadRecommendedJobs();
    loadCareerProfile();
    loadCareerInterests();
    loadInterestOptions();
    loadSkillOptions();
    loadApplications();
    loadFutureOpportunities();
    loadCoordinatorTalents();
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
    editCareerGoalsCtrl.dispose();
    super.onClose();
  }

  Future<void> loadJobs() async {
    isLoadingJobs.value = true;
    errorJobs.value = false;
    try {
      final res = await repo.getJobs();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          final list = ((res.body['content'] ?? []) as List)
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
      await AuthStatusCode.getStatus(res, (message) {
        recommendedJobs.value = ((res.body['content'] ?? []) as List)
            .map((e) => RecommendedJobModel.fromJson(e))
            .toList();
      }, (error) {});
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

      final matchesArea =
          filterArea.value == null || job.area == filterArea.value;
      final matchesSetor =
          filterSetor.value == null || job.setor == filterSetor.value;
      final matchesUnidade =
          filterUnidade.value == null || job.unidade == filterUnidade.value;
      final matchesModalidade =
          filterModalidade.value == null ||
          job.modalidade == filterModalidade.value;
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

  Future<void> loadCareerProfile() async {
    isLoadingCareerProfile.value = true;
    errorCareerProfile.value = false;
    try {
      final res = await repo.getCareerProfile();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          careerProfile.value = res.body != null
              ? CareerProfileModel.fromJson(res.body)
              : CareerProfileModel();
          _applyIdentityFromAuthProfile();
          _fillPersonalDataForm(careerProfile.value!);
        },
        (error) {
          errorCareerProfile.value = true;
        },
      );
    } catch (_) {
      errorCareerProfile.value = true;
      isLoadingCareerProfile.value = false;
    } finally {
      isLoadingCareerProfile.value = false;
    }
  }

  void _applyIdentityFromAuthProfile() {
    final p = profileService.dataProfile.value;
    final name = p?.nomeCompleto ?? '';
    final email = (p?.codUsuario != null && p!.codUsuario!.isNotEmpty)
        ? '${p.codUsuario}@unimedjp.com.br'
        : '';
    careerProfile.value
      ?..nomeCompleto = name
      ..email = email;
    editNomeCtrl.text = name;
    editEmailCtrl.text = email;
  }

  void _fillPersonalDataForm(CareerProfileModel profile) {
    final auth = profileService.dataProfile.value;
    editTelefoneCtrl.text = profile.telefone ?? auth?.telefone ?? '';
    editCidadeCtrl.text = profile.cidade ?? auth?.cidade ?? '';
    editEstadoCtrl.text = profile.estado ?? auth?.estado ?? '';
    editLinkedinCtrl.text = profile.linkedin ?? '';
    editPortfolioCtrl.text = profile.portfolio ?? '';
    editGithubCtrl.text = profile.github ?? '';
    editOutrosLinksCtrl.text = profile.outrosLinks ?? '';
    editResumoCtrl.text = profile.resumoProfissional ?? '';
  }

  bool validatePersonalData() {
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

    final body = {
      'professionalSummary': _nil(editResumoCtrl.text),
      'city': _nil(editCidadeCtrl.text),
      'state': _nil(editEstadoCtrl.text),
      'professionalPhone': _nil(editTelefoneCtrl.text),
      'linkedinUrl': _nil(editLinkedinCtrl.text),
      'portfolioUrl': _nil(editPortfolioCtrl.text),
      'githubUrl': _nil(editGithubCtrl.text),
      'otherLinks': _nil(editOutrosLinksCtrl.text),
    };

    isSavingProfile.value = true;
    var success = false;
    try {
      final res = await repo.updateCareerProfile(body);

      await AuthStatusCode.getStatus(
        res,
        (message) {
          careerProfile.value = CareerProfileModel.fromJson(res.body);
          _applyIdentityFromAuthProfile();
          success = true;
        },
        (error) async {
          _showError(error);
        },
      );
    } finally {
      isSavingProfile.value = false;
    }

    return success;
  }

  void _mutateProfile(void Function(CareerProfileModel profile) mutate) {
    final base = careerProfile.value;
    if (base == null) return;
    final updated = _cloneProfile(base);
    mutate(updated);
    careerProfile.value = updated;
  }

  String? _nil(String value) => value.trim().isEmpty ? null : value.trim();

  void _showError(String message) {
    if (Get.context != null) {
      SnackbarAppComponent.show(Get.context!, text: message);
    }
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
      errorExperienceForm.value =
          'A data final não pode ser anterior à inicial';
      return false;
    }
    if (!FormValidators.isRequired(editExpAtividadesCtrl.text)) {
      errorExperienceForm.value = 'Descreva as principais atividades';
      return false;
    }
    errorExperienceForm.value = null;
    return true;
  }

  Future<bool> addExperience() => saveExperience();

  Future<bool> updateExperience() => saveExperience();

  Future<bool> saveExperience() async {
    if (!validateExperienceForm()) return false;

    final body = {
      'company': editExpEmpresaCtrl.text.trim(),
      'position': editExpCargoCtrl.text.trim(),
      'area': editExpAreaCtrl.text.trim(),
      'startDate': _formatDate(expDataInicial.value!),
      'endDate': expTrabalhoAtualmente.value
          ? null
          : (expDataFinal.value != null
                ? _formatDate(expDataFinal.value!)
                : null),
      'current': expTrabalhoAtualmente.value,
      'description': editExpAtividadesCtrl.text.trim(),
      'mainResults': _nil(editExpResultadosCtrl.text),
    };

    isSavingExperience.value = true;
    var ok = false;
    try {
      final res = _editingExperienceId == null
          ? await repo.addExperience(body)
          : await repo.updateExperience(_editingExperienceId!, body);

      await AuthStatusCode.getStatus(res, (_) {
        final saved = ProfessionalExperienceModel.fromJson(res.body);
        _mutateProfile((p) {
          final list = [...p.experiencias];
          final i = list.indexWhere((e) => e.id == saved.id);
          if (i != -1) {
            list[i] = saved;
          } else {
            list.insert(0, saved);
          }
          p.experiencias = list;
        });
        resetExperienceForm();
        ok = true;
      }, (err) => _showError(err));
    } finally {
      isSavingExperience.value = false;
    }
    return ok;
  }

  Future<void> removeExperience(String id) async {
    isSavingExperience.value = true;
    try {
      final res = await repo.deleteExperience(id);
      await AuthStatusCode.getStatus(
        res,
        (_) => _mutateProfile(
          (p) =>
              p.experiencias = p.experiencias.where((e) => e.id != id).toList(),
        ),
        (err) => _showError(err),
      );
    } finally {
      isSavingExperience.value = false;
    }
  }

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

  Future<bool> addEducation() => saveEducation();

  Future<bool> updateEducation() => saveEducation();

  Future<bool> saveEducation() async {
    if (!validateEducationForm()) return false;

    final body = {
      'institution': editEduInstituicaoCtrl.text.trim(),
      'course': editEduCursoCtrl.text.trim(),
      'degree': editEduGrauCtrl.text.trim(),
      'startDate': _formatDate(eduDataInicial.value!),
      'endDate': eduDataFinal.value != null
          ? _formatDate(eduDataFinal.value!)
          : null,
      'status': eduSituacao.value.key,
    };

    isSavingEducation.value = true;
    var ok = false;
    try {
      final res = _editingEducationId == null
          ? await repo.addEducation(body)
          : await repo.updateEducation(_editingEducationId!, body);

      await AuthStatusCode.getStatus(res, (_) {
        final saved = EducationModel.fromJson(res.body);
        _mutateProfile((p) {
          final list = [...p.formacoes];
          final i = list.indexWhere((e) => e.id == saved.id);
          if (i != -1) {
            list[i] = saved;
          } else {
            list.insert(0, saved);
          }
          p.formacoes = list;
        });
        resetEducationForm();
        ok = true;
      }, (err) => _showError(err));
    } finally {
      isSavingEducation.value = false;
    }
    return ok;
  }

  Future<void> removeEducation(String id) async {
    isSavingEducation.value = true;
    try {
      final res = await repo.deleteEducation(id);
      await AuthStatusCode.getStatus(
        res,
        (_) => _mutateProfile(
          (p) => p.formacoes = p.formacoes.where((e) => e.id != id).toList(),
        ),
        (err) => _showError(err),
      );
    } finally {
      isSavingEducation.value = false;
    }
  }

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

  Future<bool> addCourse() => saveCourse();

  Future<bool> updateCourse() => saveCourse();

  Future<bool> saveCourse() async {
    if (!validateCourseForm()) return false;

    final body = {
      'name': editCourseNomeCtrl.text.trim(),
      'institution': _nil(editCourseInstituicaoCtrl.text),
      'completionDate': _formatDate(courseData.value!),
      'workloadHours': int.tryParse(editCourseCargaHorariaCtrl.text.trim()),
      'url': _nil(editCourseLinkCtrl.text),
      'type': coursePossuiCertificado.value ? 'CERTIFICATION' : 'COURSE',
    };

    isSavingCourse.value = true;
    var ok = false;
    try {
      final res = _editingCourseId == null
          ? await repo.addCourse(body)
          : await repo.updateCourse(_editingCourseId!, body);

      await AuthStatusCode.getStatus(res, (_) {
        final saved = CourseModel.fromJson(res.body);
        _mutateProfile((p) {
          final list = [...p.cursos];
          final i = list.indexWhere((e) => e.id == saved.id);
          if (i != -1) {
            list[i] = saved;
          } else {
            list.insert(0, saved);
          }
          p.cursos = list;
        });
        resetCourseForm();
        ok = true;
      }, (err) => _showError(err));
    } finally {
      isSavingCourse.value = false;
    }
    return ok;
  }

  Future<void> removeCourse(String id) async {
    isSavingCourse.value = true;
    try {
      final res = await repo.deleteCourse(id);
      await AuthStatusCode.getStatus(
        res,
        (_) => _mutateProfile(
          (p) => p.cursos = p.cursos.where((e) => e.id != id).toList(),
        ),
        (err) => _showError(err),
      );
    } finally {
      isSavingCourse.value = false;
    }
  }

  Future<void> addSkill(String nome) async {
    final trimmed = nome.trim();
    if (trimmed.isEmpty) return;

    final current = careerProfile.value?.competencias ?? [];
    if (current.any((e) => e.nome.toLowerCase() == trimmed.toLowerCase())) {
      editSkillCtrl.clear();
      return;
    }

    isSavingSkill.value = true;
    try {
      final res = await repo.addSkillByName({'name': trimmed});
      await AuthStatusCode.getStatus(res, (_) {
        final saved = SkillModel.fromJson(res.body);
        _mutateProfile((p) {
          if (!p.competencias.any((e) => e.id == saved.id)) {
            p.competencias = [...p.competencias, saved];
          }
        });
      }, (err) => _showError(err));
    } finally {
      isSavingSkill.value = false;
    }

    editSkillCtrl.clear();
  }

  Future<void> removeSkill(String id) async {
    isSavingSkill.value = true;
    try {
      final res = await repo.deleteSkill(id);
      await AuthStatusCode.getStatus(
        res,
        (_) => _mutateProfile(
          (p) =>
              p.competencias = p.competencias.where((e) => e.id != id).toList(),
        ),
        (err) => _showError(err),
      );
    } finally {
      isSavingSkill.value = false;
    }
  }

  Future<void> addLanguage() async {
    final trimmed = editIdiomaCtrl.text.trim();
    if (trimmed.isEmpty) return;

    isSavingLanguage.value = true;
    try {
      final res = await repo.addLanguage({
        'language': trimmed,
        'level': idiomaNivel.value.key,
      });
      await AuthStatusCode.getStatus(res, (_) {
        final saved = LanguageModel.fromJson(res.body);
        _mutateProfile((p) {
          if (!p.idiomas.any((e) => e.id == saved.id)) {
            p.idiomas = [...p.idiomas, saved];
          }
        });
        editIdiomaCtrl.clear();
        idiomaNivel.value = LanguageLevelEnum.basico;
      }, (err) => _showError(err));
    } finally {
      isSavingLanguage.value = false;
    }
  }

  Future<void> removeLanguage(String id) async {
    isSavingLanguage.value = true;
    try {
      final res = await repo.deleteLanguage(id);
      await AuthStatusCode.getStatus(
        res,
        (_) => _mutateProfile(
          (p) => p.idiomas = p.idiomas.where((e) => e.id != id).toList(),
        ),
        (err) => _showError(err),
      );
    } finally {
      isSavingLanguage.value = false;
    }
  }

  Future<void> loadCareerInterests() async {
    isLoadingCareerInterests.value = true;
    try {
      final res = await repo.getCareerInterests();
      await AuthStatusCode.getStatus(res, (message) {
        final interests = res.body != null
            ? CareerInterestModel.fromJson(res.body)
            : CareerInterestModel();
        careerInterests.value = interests;
        selectedInterestAreas.value = interests.areasInteresse;
        desiredPositions.value = interests.cargosDesejados;
        openToOpportunities.value = interests.abertoOportunidadesInternas;
        wantSuggestions.value = interests.desejaReceberSugestoes;
        editCareerGoalsCtrl.text = interests.objetivosCarreira ?? '';
      }, (error) {});
    } catch (_) {
    } finally {
      isLoadingCareerInterests.value = false;
    }
  }

  Future<void> loadInterestOptions() async {
    try {
      final results = await Future.wait([
        repo.getInterestOptions('AREA'),
        repo.getInterestOptions('POSITION'),
      ]);

      await AuthStatusCode.getStatus(results[0], (_) {
        final areas = (results[0].body as List?)?.cast<String>();
        if (areas != null && areas.isNotEmpty)
          interestAreaOptions.value = areas;
      }, (_) {});

      await AuthStatusCode.getStatus(results[1], (_) {
        final positions = (results[1].body as List?)?.cast<String>();
        if (positions != null && positions.isNotEmpty) {
          desiredPositionOptions.value = positions;
        }
      }, (_) {});
    } catch (_) {
      // Mantém o fallback estático de JobPortalSuggestions em caso de erro.
    }
  }

  /// Sugestões de competências vêm do catálogo do backend
  /// (`GET /career/skills`, cadastrável no painel admin). Se a chamada
  /// falhar ou o catálogo estiver vazio, mantém o fallback estático.
  Future<void> loadSkillOptions() async {
    try {
      final res = await repo.getSkillCatalog();
      await AuthStatusCode.getStatus(res, (_) {
        final names = ((res.body['content'] ?? []) as List)
            .map((e) => (e['name'] ?? '').toString().trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        if (names.isNotEmpty) skillOptions.value = names;
      }, (_) {});
    } catch (_) {
      // Mantém o fallback estático de JobPortalSuggestions em caso de erro.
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

  /// Cargos desejados agora só podem ser selecionados a partir do catálogo
  /// cadastrado pelo RH (`desiredPositionOptions`) — sem texto livre.
  void toggleDesiredPosition(String position) {
    final exists = desiredPositions.value.any(
      (e) => e.titulo.toLowerCase() == position.toLowerCase(),
    );
    if (exists) {
      desiredPositions.value = desiredPositions.value
          .where((e) => e.titulo.toLowerCase() != position.toLowerCase())
          .toList();
    } else {
      desiredPositions.value = [
        ...desiredPositions.value,
        DesiredPositionModel(id: position, titulo: position),
      ];
    }
  }

  Future<bool> saveCareerInterests() async {
    final body = {
      'careerObjective': _nil(editCareerGoalsCtrl.text),
      'openToOpportunities': openToOpportunities.value,
      'wantsRecommendations': wantSuggestions.value,
      'areas': selectedInterestAreas.value,
      'sectors': careerInterests.value?.setoresInteresse ?? <String>[],
      'desiredPositions': desiredPositions.value.map((e) => e.titulo).toList(),
    };

    isSavingInterests.value = true;
    var success = false;
    try {
      final res = await repo.updateCareerInterests(body);

      await AuthStatusCode.getStatus(
        res,
        (message) {
          final interests = CareerInterestModel.fromJson(res.body);
          careerInterests.value = interests;
          selectedInterestAreas.value = interests.areasInteresse;
          desiredPositions.value = interests.cargosDesejados;
          openToOpportunities.value = interests.abertoOportunidadesInternas;
          wantSuggestions.value = interests.desejaReceberSugestoes;
          editCareerGoalsCtrl.text = interests.objetivosCarreira ?? '';
          success = true;
        },
        (error) async {
          _showError(error);
        },
      );
    } finally {
      isSavingInterests.value = false;
    }

    return success;
  }

  Future<void> loadApplications() async {
    isLoadingApplications.value = true;
    errorApplications.value = false;
    try {
      final res = await repo.getApplications();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          applications.value = ((res.body['content'] ?? []) as List)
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
      await AuthStatusCode.getStatus(res, (message) {
        selectedApplication.value = JobApplicationModel.fromJson(res.body);
      }, (error) {});
    } catch (_) {
    } finally {
      isLoadingApplicationDetails.value = false;
    }
  }

  bool isJobApplied(String? jobId) =>
      applications.value.any((e) => e.job.id == jobId);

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

  Future<void> confirmApplication() async {
    final job = jobPendingApplication.value;
    if (job?.id == null) return;

    isConfirmingApplication.value = true;
    try {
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
    } finally {
      isConfirmingApplication.value = false;
    }
  }

  Future<void> loadFutureOpportunities() async {
    isLoadingFutureOpportunities.value = true;
    try {
      final res = await repo.getFutureOpportunities();
      await AuthStatusCode.getStatus(res, (message) {
        futureOpportunities.value = ((res.body['content'] ?? []) as List)
            .map((e) => FutureOpportunityInterestModel.fromJson(e))
            .toList();
      }, (error) {});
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
    await AuthStatusCode.getStatus(res, (message) {
      futureOpportunities.value = futureOpportunities.value
          .where((e) => e.id != id)
          .toList();
    }, (error) {});
  }

  /// Quem tem "COORDENADOR(A)" no cargo pode ver os talentos interessados
  /// na sua área — equivalente mobile da tela "Interesses de Carreira" do
  /// painel admin, restrita à área do coordenador.
  bool get isCoordinator => coordinatorTalents.value.coordenador;

  String get coordinatorSector => coordinatorTalents.value.setor ?? '';

  List<String> get coordinatorAreas =>
      coordinatorTalents.value.talentosPorArea.keys.toList();

  int coordinatorTalentsCount(String area) =>
      coordinatorTalents.value.talentosPorArea[area]?.length ?? 0;

  /// Talentos da área selecionada, ou de todas as áreas (sem repetir
  /// colaborador) quando nenhuma está selecionada.
  List<TalentModel> get visibleCoordinatorTalents {
    final byArea = coordinatorTalents.value.talentosPorArea;
    final area = selectedCoordinatorArea.value;
    if (area != null) return byArea[area] ?? [];

    final seen = <String>{};
    return byArea.values
        .expand((list) => list)
        .where((talent) => seen.add(talent.userId))
        .toList();
  }

  void selectCoordinatorArea(String? area) {
    selectedCoordinatorArea.value = area;
  }

  String? _selectedTalentUserId;

  Future<void> reloadTalentCurriculum() async {
    if (_selectedTalentUserId != null) {
      await loadTalentCurriculum(_selectedTalentUserId!);
    }
  }

  Future<void> loadTalentCurriculum(String userId) async {
    _selectedTalentUserId = userId;
    isLoadingTalentCurriculum.value = true;
    errorTalentCurriculum.value = false;
    selectedTalentCurriculum.value = null;
    try {
      final res = await repo.getCoordinatorTalentCurriculum(userId);
      await AuthStatusCode.getStatus(
        res,
        (message) {
          selectedTalentCurriculum.value = TalentCurriculumModel.fromJson(
            res.body,
          );
        },
        (error) {
          errorTalentCurriculum.value = true;
        },
      );
    } catch (_) {
      errorTalentCurriculum.value = true;
    } finally {
      isLoadingTalentCurriculum.value = false;
    }
  }

  Future<void> loadCoordinatorTalents() async {
    isLoadingCoordinatorTalents.value = true;
    errorCoordinatorTalents.value = false;
    selectedCoordinatorArea.value = null;
    try {
      final res = await repo.getCoordinatorTalents();
      await AuthStatusCode.getStatus(
        res,
        (message) {
          coordinatorTalents.value = CoordinatorTalentsModel.fromJson(
            res.body,
          );
        },
        (error) {
          errorCoordinatorTalents.value = true;
        },
      );
    } catch (_) {
      errorCoordinatorTalents.value = true;
    } finally {
      isLoadingCoordinatorTalents.value = false;
    }
  }

  int get openJobsCount => jobs.value.where((e) => e.aberta).length;

  int get compatibleJobsCount => recommendedJobs.value.length;

  int get applicationsInProgressCount =>
      applications.value.where((e) => !e.status.isFinal).length;

  int get profileCompletionPercentage =>
      careerProfile.value?.completionPercentage ?? 0;

  /// `true` somente quando o currículo interno está 100% preenchido. Usado
  /// para bloquear (em cinza) as telas do jobportal que não fazem parte do
  /// próprio cadastro do currículo (vagas, candidaturas, interesses de
  /// carreira, banco de oportunidades futuras) até que ele esteja completo.
  bool get isCareerProfileComplete => profileCompletionPercentage == 100;

  List<String> _distinctValues(Iterable<String?> values) {
    final list = values
        .whereType<String>()
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    list.sort();
    return list;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
