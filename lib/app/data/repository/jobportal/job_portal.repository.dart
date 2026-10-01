import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';
import '../../provider/api.provider.dart';

/// Portal de Carreira e Talentos Internos — todos os endpoints do módulo
/// `career` do backend. O usuário é sempre resolvido pelo JWT no backend, então
/// nenhum método recebe `userId`. Padrão idêntico ao `FeedRepository`.
class JobPortalRepository {
  final ApiProvider api = ApiProvider();

  // ------------------------------------------------------------------ Vagas
  Future<Response> getJobs({
    String? search,
    String? area,
    int page = 0,
    int size = 50,
  }) async {
    return AsyncExtension.retry(
      () => api.sendGet(
        router: '/career/jobs',
        query: {
          'page': '$page',
          'size': '$size',
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
          if (area != null && area.trim().isNotEmpty) 'area': area.trim(),
        },
      ),
      logDebug: 'getJobs',
    );
  }

  Future<Response> getRecommendedJobs({int page = 0, int size = 50}) async {
    return AsyncExtension.retry(
      () => api.sendGet(
        router: '/career/jobs/recommended',
        query: {'page': '$page', 'size': '$size'},
      ),
      logDebug: 'getRecommendedJobs',
    );
  }

  Future<Response> getJobDetails(String jobId) async {
    return AsyncExtension.retry(
      () => api.sendGet(router: '/career/jobs/$jobId'),
      logDebug: 'getJobDetails',
    );
  }

  // --------------------------------------------------- Perfil (dados pessoais)
  Future<Response> getCareerProfile() async {
    return AsyncExtension.retry(
      () => api.sendGet(router: '/career/profile'),
      logDebug: 'getCareerProfile',
    );
  }

  Future<Response> updateCareerProfile(Map<String, dynamic> body) async {
    return AsyncExtension.retry(
      () => api.sendPut(
        router: '/career/profile',
        body: body,
        skipLoading: true,
      ),
      logDebug: 'updateCareerProfile',
    );
  }

  // ---------------------------------------------------- Experiências
  Future<Response> addExperience(Map<String, dynamic> body) => AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/profile/experiences',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'addExperience',
      );

  Future<Response> updateExperience(String id, Map<String, dynamic> body) =>
      AsyncExtension.retry(
        () => api.sendPut(
          router: '/career/profile/experiences/$id',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'updateExperience',
      );

  Future<Response> deleteExperience(String id) => AsyncExtension.retry(
        () => api.sendDelete(
          router: '/career/profile/experiences/$id',
          skipLoading: true,
        ),
        logDebug: 'deleteExperience',
      );

  // ---------------------------------------------------- Formação acadêmica
  Future<Response> addEducation(Map<String, dynamic> body) => AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/profile/educations',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'addEducation',
      );

  Future<Response> updateEducation(String id, Map<String, dynamic> body) =>
      AsyncExtension.retry(
        () => api.sendPut(
          router: '/career/profile/educations/$id',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'updateEducation',
      );

  Future<Response> deleteEducation(String id) => AsyncExtension.retry(
        () => api.sendDelete(
          router: '/career/profile/educations/$id',
          skipLoading: true,
        ),
        logDebug: 'deleteEducation',
      );

  // ---------------------------------------------------- Cursos e certificações
  Future<Response> addCourse(Map<String, dynamic> body) => AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/profile/courses',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'addCourse',
      );

  Future<Response> updateCourse(String id, Map<String, dynamic> body) =>
      AsyncExtension.retry(
        () => api.sendPut(
          router: '/career/profile/courses/$id',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'updateCourse',
      );

  Future<Response> deleteCourse(String id) => AsyncExtension.retry(
        () => api.sendDelete(
          router: '/career/profile/courses/$id',
          skipLoading: true,
        ),
        logDebug: 'deleteCourse',
      );

  // ---------------------------------------------------- Idiomas
  Future<Response> addLanguage(Map<String, dynamic> body) => AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/profile/languages',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'addLanguage',
      );

  Future<Response> updateLanguage(String id, Map<String, dynamic> body) =>
      AsyncExtension.retry(
        () => api.sendPut(
          router: '/career/profile/languages/$id',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'updateLanguage',
      );

  Future<Response> deleteLanguage(String id) => AsyncExtension.retry(
        () => api.sendDelete(
          router: '/career/profile/languages/$id',
          skipLoading: true,
        ),
        logDebug: 'deleteLanguage',
      );

  // ---------------------------------------------------- Competências
  /// Texto livre: o backend acha a skill no catálogo ou cria. Body `{"name": ...}`.
  Future<Response> addSkillByName(Map<String, dynamic> body) => AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/profile/skills/by-name',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'addSkillByName',
      );

  Future<Response> updateSkill(String id, Map<String, dynamic> body) =>
      AsyncExtension.retry(
        () => api.sendPut(
          router: '/career/profile/skills/$id',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'updateSkill',
      );

  /// Catálogo global de competências (sugestões da tela "Minhas Competências").
  Future<Response> getSkillCatalog({int size = 200}) => AsyncExtension.retry(
        () => api.sendGet(
          router: '/career/skills',
          query: {'page': '0', 'size': '$size'},
          skipLoading: true,
        ),
        logDebug: 'getSkillCatalog',
      );

  Future<Response> deleteSkill(String id) => AsyncExtension.retry(
        () => api.sendDelete(
          router: '/career/profile/skills/$id',
          skipLoading: true,
        ),
        logDebug: 'deleteSkill',
      );

  // ---------------------------------------------------- Interesses de carreira
  Future<Response> getCareerInterests() => AsyncExtension.retry(
        () => api.sendGet(router: '/career/interests'),
        logDebug: 'getCareerInterests',
      );

  Future<Response> updateCareerInterests(Map<String, dynamic> body) =>
      AsyncExtension.retry(
        () => api.sendPut(
          router: '/career/interests',
          body: body,
          skipLoading: true,
        ),
        logDebug: 'updateCareerInterests',
      );

  Future<Response> getInterestOptions(String type) => AsyncExtension.retry(
        () => api.sendGet(
          router: '/career/interests/options',
          query: {'type': type},
          skipLoading: true,
        ),
        logDebug: 'getInterestOptions',
      );

  // -------------------------------------- Interesse em futuras oportunidades
  Future<Response> getFutureOpportunities({int page = 0, int size = 50}) =>
      AsyncExtension.retry(
        () => api.sendGet(
          router: '/career/interests/history',
          query: {'page': '$page', 'size': '$size'},
        ),
        logDebug: 'getFutureOpportunities',
      );

  Future<Response> expressInterestInJob(String jobId) => AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/interests/jobs/$jobId',
          skipLoading: true,
        ),
        logDebug: 'expressInterestInJob',
      );

  Future<Response> expressInterestInCareerArea(String area) =>
      AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/interests/areas',
          body: {'area': area},
          skipLoading: true,
        ),
        logDebug: 'expressInterestInCareerArea',
      );

  Future<Response> removeFutureOpportunity(String id) => AsyncExtension.retry(
        () => api.sendDelete(
          router: '/career/interests/$id',
          skipLoading: true,
        ),
        logDebug: 'removeFutureOpportunity',
      );

  // ------------------------------------- Coordenação (talentos da área)
  /// O backend identifica o coordenador (cargo) e a área (setor) pelo JWT.
  Future<Response> getCoordinatorTalents() => AsyncExtension.retry(
        () => api.sendGet(
          router: '/career/coordinator/talents',
          skipLoading: true,
        ),
        logDebug: 'getCoordinatorTalents',
      );

  Future<Response> getCoordinatorTalentCurriculum(String userId) =>
      AsyncExtension.retry(
        () => api.sendGet(
          router: '/career/coordinator/talents/$userId',
          skipLoading: true,
        ),
        logDebug: 'getCoordinatorTalentCurriculum',
      );

  // ---------------------------------------------------- Candidaturas
  Future<Response> getApplications({int page = 0, int size = 50}) =>
      AsyncExtension.retry(
        () => api.sendGet(
          router: '/career/applications',
          query: {'page': '$page', 'size': '$size'},
        ),
        logDebug: 'getApplications',
      );

  Future<Response> getApplicationDetails(String id) => AsyncExtension.retry(
        () => api.sendGet(router: '/career/applications/$id'),
        logDebug: 'getApplicationDetails',
      );

  Future<Response> applyForJob(String jobId, {String? notes}) =>
      AsyncExtension.retry(
        () => api.sendPost(
          router: '/career/jobs/$jobId/applications',
          body: (notes != null && notes.trim().isNotEmpty)
              ? {'notes': notes.trim()}
              : null,
          skipLoading: true,
        ),
        logDebug: 'applyForJob',
      );
}
