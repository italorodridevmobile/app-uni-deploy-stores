import '../../../modules/collaborator/jobportal/enums/application_status.enum.dart';
import 'application_feedback.model.dart';
import 'application_timeline.model.dart';
import 'internal_job.model.dart';

class JobApplicationModel {
  String id;
  InternalJobModel job;

  /// Data/hora ISO 8601 (LocalDateTime) da candidatura.
  String dataCandidatura;
  ApplicationStatusEnum status;
  List<ApplicationTimelineModel> timeline;
  ApplicationFeedbackModel? feedback;

  /// Observações enviadas na candidatura (só vem no detalhe).
  String? curriculoEnviadoResumo;

  JobApplicationModel({
    required this.id,
    required this.job,
    required this.dataCandidatura,
    required this.status,
    this.timeline = const [],
    this.feedback,
    this.curriculoEnviadoResumo,
  });

  /// Mapeia `JobApplicationResponse` (lista) e `JobApplicationDetailsResponse`
  /// (detalhe, com `timeline`/`feedback`/`notes`). O backend não devolve a vaga
  /// completa — só `jobId` + `jobTitle`.
  JobApplicationModel.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      job = InternalJobModel(
        id: json['jobId']?.toString(),
        cargo: json['jobTitle'],
      ),
      dataCandidatura = json['applicationDate'] ?? '',
      status = ApplicationStatusEnum.fromKey(json['status'] ?? ''),
      timeline = (json['timeline'] as List?)
              ?.map((e) => ApplicationTimelineModel.fromJson(e))
              .toList() ??
          const [],
      feedback = json['feedback'] != null
          ? ApplicationFeedbackModel.fromJson(json['feedback'])
          : null,
      curriculoEnviadoResumo = json['notes'];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobId': job.id,
      'jobTitle': job.cargo,
      'applicationDate': dataCandidatura,
      'status': status.key,
      'timeline': timeline.map((e) => e.toJson()).toList(),
      'feedback': feedback?.toJson(),
      'notes': curriculoEnviadoResumo,
    };
  }
}
