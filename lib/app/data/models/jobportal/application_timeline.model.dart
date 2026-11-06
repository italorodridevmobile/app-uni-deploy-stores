import '../../../modules/collaborator/jobportal/enums/application_status.enum.dart';

class ApplicationTimelineModel {
  ApplicationStatusEnum status;
  String data;
  String? descricao;

  ApplicationTimelineModel({
    required this.status,
    required this.data,
    this.descricao,
  });

  ApplicationTimelineModel.fromJson(Map<String, dynamic> json)
    : status = ApplicationStatusEnum.fromKey(json['newStatus'] ?? ''),
      data = json['changeDate'] ?? '',
      descricao = json['note'];

  Map<String, dynamic> toJson() {
    return {'newStatus': status.key, 'changeDate': data, 'note': descricao};
  }
}
