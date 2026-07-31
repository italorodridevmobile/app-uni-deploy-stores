import 'package:get/get.dart';

import '../../../services/authentication.service.dart';
import '../../mocks/jobportal/jobportal_mock.datasource.dart';
import '../../models/jobportal/career_interest.model.dart';
import '../../models/jobportal/career_profile.model.dart';
import '../../provider/api.provider.dart';

/// Isola completamente a origem dos dados do Portal de Carreira e Talentos
/// Internos. Hoje todos os métodos delegam para [JobPortalMockDataSource];
/// quando o backend estiver disponível, basta trocar cada implementação
/// por uma chamada [api] (sendGet/sendPost/...), mantendo a mesma
/// assinatura `Future<Response>` já usada pelo restante do app — a UI e o
/// Controller não precisam mudar.
class JobPortalRepository {
  ApiProvider api = ApiProvider();

  AuthenticationService getUser() => Get.find<AuthenticationService>();

  // TODO(backend): GET /jobportal/jobs
  Future<Response> getJobs() => JobPortalMockDataSource.getJobs();

  // TODO(backend): GET /jobportal/jobs/recommended?userId={userId}
  Future<Response> getRecommendedJobs() =>
      JobPortalMockDataSource.getRecommendedJobs();

  // TODO(backend): GET /jobportal/jobs/{jobId}
  Future<Response> getJobDetails(String jobId) =>
      JobPortalMockDataSource.getJobDetails(jobId);

  // TODO(backend): GET /jobportal/career-profile/{userId}
  Future<Response> getCareerProfile() =>
      JobPortalMockDataSource.getCareerProfile();

  // TODO(backend): PUT /jobportal/career-profile/{userId}
  Future<Response> saveCareerProfile(CareerProfileModel profile) =>
      JobPortalMockDataSource.saveCareerProfile(profile);

  // TODO(backend): GET /jobportal/career-interests/{userId}
  Future<Response> getCareerInterests() =>
      JobPortalMockDataSource.getCareerInterests();

  // TODO(backend): PUT /jobportal/career-interests/{userId}
  Future<Response> saveCareerInterests(CareerInterestModel interests) =>
      JobPortalMockDataSource.saveCareerInterests(interests);

  // TODO(backend): GET /jobportal/applications/{userId}
  Future<Response> getApplications() =>
      JobPortalMockDataSource.getApplications();

  // TODO(backend): GET /jobportal/applications/{applicationId}
  Future<Response> getApplicationDetails(String applicationId) =>
      JobPortalMockDataSource.getApplicationDetails(applicationId);

  // TODO(backend): POST /jobportal/applications { jobId, userId }
  Future<Response> applyForJob(String jobId) =>
      JobPortalMockDataSource.applyForJob(jobId);

  // TODO(backend): GET /jobportal/future-opportunities/{userId}
  Future<Response> getFutureOpportunities() =>
      JobPortalMockDataSource.getFutureOpportunities();

  // TODO(backend): POST /jobportal/future-opportunities { jobId, userId }
  Future<Response> expressInterestInJob(String jobId) =>
      JobPortalMockDataSource.expressInterestInJob(jobId);

  // TODO(backend): POST /jobportal/future-opportunities { area, userId }
  Future<Response> expressInterestInCareerArea(String area) =>
      JobPortalMockDataSource.expressInterestInCareerArea(area);

  // TODO(backend): DELETE /jobportal/future-opportunities/{id}
  Future<Response> removeFutureOpportunity(String id) =>
      JobPortalMockDataSource.removeFutureOpportunity(id);
}
