import '../../../modules/collaborator/jobportal/enums/education_status.enum.dart';

class EducationModel {
  String id;
  String instituicao;
  String curso;
  String grauFormacao;

  /// Datas no formato ISO 8601 (yyyy-MM-dd).
  String dataInicial;
  String? dataFinal;
  EducationStatusEnum situacao;

  EducationModel({
    required this.id,
    required this.instituicao,
    required this.curso,
    required this.grauFormacao,
    required this.dataInicial,
    this.dataFinal,
    this.situacao = EducationStatusEnum.concluido,
  });

  EducationModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      instituicao = json['instituicao'],
      curso = json['curso'],
      grauFormacao = json['grauFormacao'],
      dataInicial = json['dataInicial'],
      dataFinal = json['dataFinal'],
      situacao = EducationStatusEnum.fromKey(json['situacao'] ?? '');

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'instituicao': instituicao,
      'curso': curso,
      'grauFormacao': grauFormacao,
      'dataInicial': dataInicial,
      'dataFinal': dataFinal,
      'situacao': situacao.key,
    };
  }
}
