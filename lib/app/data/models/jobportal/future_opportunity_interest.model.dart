import '../../../modules/collaborator/jobportal/enums/interest_type.enum.dart';

class FutureOpportunityInterestModel {
  String id;
  InterestTypeEnum tipo;
  String titulo;
  String? area;
  String? jobId;

  /// Data/hora ISO 8601 (LocalDateTime) do registro do interesse.
  String data;

  FutureOpportunityInterestModel({
    required this.id,
    required this.tipo,
    required this.titulo,
    this.area,
    this.jobId,
    required this.data,
  });

  /// Mapeia `OpportunityInterestResponse` do backend `career`.
  FutureOpportunityInterestModel.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      tipo = InterestTypeEnum.fromKey(json['type'] ?? ''),
      titulo = (json['jobTitle'] ?? json['position'] ?? json['area'] ?? '')
          .toString(),
      area = json['area'],
      jobId = json['jobId']?.toString(),
      data = json['interestDate'] ?? '';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': tipo.key,
      'jobTitle': titulo,
      'area': area,
      'jobId': jobId,
      'interestDate': data,
    };
  }
}
