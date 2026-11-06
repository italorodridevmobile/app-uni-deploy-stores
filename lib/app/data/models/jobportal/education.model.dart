import '../../../modules/collaborator/jobportal/enums/education_status.enum.dart';

class EducationModel {
  String id;
  String instituicao;
  String curso;
  String grauFormacao;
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
    : id = '${json['id']}',
      instituicao = json['institution'] ?? '',
      curso = json['course'] ?? '',
      grauFormacao = json['degree'] ?? '',
      dataInicial = json['startDate'] ?? '',
      dataFinal = json['endDate'],
      situacao = EducationStatusEnum.fromKey(json['status'] ?? '');

  Map<String, dynamic> toJson() {
    return {
      'institution': instituicao,
      'course': curso,
      'degree': grauFormacao,
      'startDate': dataInicial,
      'endDate': dataFinal,
      'status': situacao.key,
    };
  }
}
