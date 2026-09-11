import '../../../modules/collaborator/jobportal/enums/application_status.enum.dart';

class ApplicationTimelineModel {
  ApplicationStatusEnum status;

  /// Data/hora ISO 8601 (LocalDateTime) da mudança de status.
  String data;
  String? descricao;

  ApplicationTimelineModel({
    required this.status,
    required this.data,
    this.descricao,
  });

  /// Mapeia `JobApplicationHistoryResponse` do backend `career`.
  ApplicationTimelineModel.fromJson(Map<String, dynamic> json)
    : status = ApplicationStatusEnum.fromKey(json['newStatus'] ?? ''),
      data = json['changeDate'] ?? '',
      descricao = json['note'];

  Map<String, dynamic> toJson() {
    return {'newStatus': status.key, 'changeDate': data, 'note': descricao};
  }
}
