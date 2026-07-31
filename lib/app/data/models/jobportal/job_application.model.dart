import '../../../modules/collaborator/jobportal/enums/application_status.enum.dart';
import 'application_feedback.model.dart';
import 'application_timeline.model.dart';
import 'internal_job.model.dart';

class JobApplicationModel {
  String id;
  InternalJobModel job;

  /// Data no formato ISO 8601 (yyyy-MM-dd).
  String dataCandidatura;
  ApplicationStatusEnum status;
  List<ApplicationTimelineModel> timeline;
  ApplicationFeedbackModel? feedback;

  /// Rótulo do currículo interno enviado junto com a candidatura
  /// (ex.: "Perfil profissional enviado em 20/07/2026").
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

  JobApplicationModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      job = InternalJobModel.fromJson(json['job']),
      dataCandidatura = json['dataCandidatura'],
      status = ApplicationStatusEnum.fromKey(json['status']),
      timeline = json['timeline'] != null
          ? List<ApplicationTimelineModel>.from(
              (json['timeline'] as List).map(
                (e) => ApplicationTimelineModel.fromJson(e),
              ),
            )
          : [],
      feedback = json['feedback'] != null
          ? ApplicationFeedbackModel.fromJson(json['feedback'])
          : null,
      curriculoEnviadoResumo = json['curriculoEnviadoResumo'];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'job': job.toJson(),
      'dataCandidatura': dataCandidatura,
      'status': status.key,
      'timeline': timeline.map((e) => e.toJson()).toList(),
      'feedback': feedback?.toJson(),
      'curriculoEnviadoResumo': curriculoEnviadoResumo,
    };
  }
}
