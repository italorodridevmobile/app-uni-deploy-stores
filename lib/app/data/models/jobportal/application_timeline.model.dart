import '../../../modules/collaborator/jobportal/enums/application_status.enum.dart';

class ApplicationTimelineModel {
  ApplicationStatusEnum status;

  /// Data no formato ISO 8601 (yyyy-MM-dd).
  String data;
  String? descricao;

  ApplicationTimelineModel({
    required this.status,
    required this.data,
    this.descricao,
  });

  ApplicationTimelineModel.fromJson(Map<String, dynamic> json)
    : status = ApplicationStatusEnum.fromKey(json['status']),
      data = json['data'],
      descricao = json['descricao'];

  Map<String, dynamic> toJson() {
    return {'status': status.key, 'data': data, 'descricao': descricao};
  }
}
