import '../../../modules/collaborator/jobportal/enums/interest_type.enum.dart';

class FutureOpportunityInterestModel {
  String id;
  InterestTypeEnum tipo;
  String titulo;
  String? area;
  String? jobId;

  /// Data no formato ISO 8601 (yyyy-MM-dd).
  String data;

  FutureOpportunityInterestModel({
    required this.id,
    required this.tipo,
    required this.titulo,
    this.area,
    this.jobId,
    required this.data,
  });

  FutureOpportunityInterestModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      tipo = InterestTypeEnum.fromKey(json['tipo']),
      titulo = json['titulo'],
      area = json['area'],
      jobId = json['jobId'],
      data = json['data'];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tipo': tipo.key,
      'titulo': titulo,
      'area': area,
      'jobId': jobId,
      'data': data,
    };
  }
}
