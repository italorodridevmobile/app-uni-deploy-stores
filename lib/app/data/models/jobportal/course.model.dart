class CourseModel {
  String id;
  String nome;
  String instituicao;

  /// Data no formato ISO 8601 (yyyy-MM-dd).
  String data;
  int? cargaHoraria;
  String? link;

  /// Indica se o curso emitiu certificação formal (`type == CERTIFICATION`).
  bool possuiCertificado;

  CourseModel({
    required this.id,
    required this.nome,
    required this.instituicao,
    required this.data,
    this.cargaHoraria,
    this.link,
    this.possuiCertificado = false,
  });

  /// Mapeia `CareerCourseResponse` do backend `career`.
  CourseModel.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      nome = json['name'] ?? '',
      instituicao = json['institution'] ?? '',
      data = json['completionDate'] ?? '',
      cargaHoraria = json['workloadHours'],
      link = json['url'],
      possuiCertificado = json['type'] == 'CERTIFICATION';

  Map<String, dynamic> toJson() {
    return {
      'name': nome,
      'institution': instituicao,
      'completionDate': data,
      'workloadHours': cargaHoraria,
      'url': link,
      'type': possuiCertificado ? 'CERTIFICATION' : 'COURSE',
    };
  }
}
