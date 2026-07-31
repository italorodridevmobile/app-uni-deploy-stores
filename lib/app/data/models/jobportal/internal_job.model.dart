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

  InternalJobModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      cargo = json['cargo'],
      area = json['area'],
      setor = json['setor'],
      unidade = json['unidade'],
      local = json['local'],
      modalidade = json['modalidade'] != null
          ? JobModalityEnum.fromKey(json['modalidade'])
          : null,
      tipoVaga = json['tipoVaga'] != null
          ? JobTypeEnum.fromKey(json['tipoVaga'])
          : null,
      dataPublicacao = json['dataPublicacao'],
      prazoCandidatura = json['prazoCandidatura'],
      descricaoResumida = json['descricaoResumida'],
      principaisRequisitos = json['principaisRequisitos'] != null
          ? List<String>.from(json['principaisRequisitos'])
          : [],
      aberta = json['aberta'] ?? true;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cargo': cargo,
      'area': area,
      'setor': setor,
      'unidade': unidade,
      'local': local,
      'modalidade': modalidade?.key,
      'tipoVaga': tipoVaga?.key,
      'dataPublicacao': dataPublicacao,
      'prazoCandidatura': prazoCandidatura,
      'descricaoResumida': descricaoResumida,
      'principaisRequisitos': principaisRequisitos,
      'aberta': aberta,
    };
  }
}
