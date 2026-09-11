import '../../../modules/collaborator/jobportal/enums/job_modality.enum.dart';
import '../../../modules/collaborator/jobportal/enums/job_type.enum.dart';

class InternalJobModel {
  String? id;
  String? cargo;
  String? area;
  String? setor;
  String? unidade;
  String? local;
  JobModalityEnum? modalidade;
  JobTypeEnum? tipoVaga;

  /// Datas no formato ISO 8601 (yyyy-MM-dd).
  String? dataPublicacao;
  String? prazoCandidatura;

  String? descricaoResumida;
  List<String> principaisRequisitos;
  bool aberta;

  InternalJobModel({
    this.id,
    this.cargo,
    this.area,
    this.setor,
    this.unidade,
    this.local,
    this.modalidade,
    this.tipoVaga,
    this.dataPublicacao,
    this.prazoCandidatura,
    this.descricaoResumida,
    this.principaisRequisitos = const [],
    this.aberta = true,
  });

  /// Mapeia `JobSummaryResponse` (lista de vagas / vaga aninhada em recomendadas).
  InternalJobModel.fromJson(Map<String, dynamic> json)
    : id = json['id']?.toString(),
      cargo = json['title'],
      area = json['area'],
      setor = json['sector'],
      unidade = json['unit'],
      local = json['location'],
      modalidade = json['modality'] != null
          ? JobModalityEnum.fromKey(json['modality'])
          : null,
      tipoVaga = json['type'] != null ? JobTypeEnum.fromKey(json['type']) : null,
      dataPublicacao = json['publishedAt'],
      prazoCandidatura = json['applicationDeadline'],
      descricaoResumida = null,
      principaisRequisitos = const [],
      aberta = json['status'] == 'OPEN';

  /// Mapeia o payload FLAT de `JobDetailsResponse` (não tem `job` aninhado).
  InternalJobModel.fromFlatDetails(Map<String, dynamic> json)
    : id = json['id']?.toString(),
      cargo = json['title'],
      area = json['area'],
      setor = json['sector'],
      unidade = json['unit'],
      local = json['location'],
      modalidade = json['modality'] != null
          ? JobModalityEnum.fromKey(json['modality'])
          : null,
      tipoVaga = json['type'] != null ? JobTypeEnum.fromKey(json['type']) : null,
      dataPublicacao = json['publishedAt'],
      prazoCandidatura = json['applicationDeadline'],
      descricaoResumida = json['description'],
      principaisRequisitos = const [],
      aberta = json['status'] == 'OPEN';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': cargo,
      'area': area,
      'sector': setor,
      'unit': unidade,
      'location': local,
      'modality': modalidade?.key,
      'type': tipoVaga?.key,
      'publishedAt': dataPublicacao,
      'applicationDeadline': prazoCandidatura,
      'status': aberta ? 'OPEN' : 'CLOSED',
    };
  }
}
