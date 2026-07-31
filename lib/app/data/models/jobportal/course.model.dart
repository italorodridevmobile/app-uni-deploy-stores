class CourseModel {
  String id;
  String nome;
  String instituicao;

  /// Data no formato ISO 8601 (yyyy-MM-dd).
  String data;
  int? cargaHoraria;
  String? link;

  /// Indica se o curso emitiu certificação formal.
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

  CourseModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      nome = json['nome'],
      instituicao = json['instituicao'],
      data = json['data'],
      cargaHoraria = json['cargaHoraria'],
      link = json['link'],
      possuiCertificado = json['possuiCertificado'] ?? false;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'instituicao': instituicao,
      'data': data,
      'cargaHoraria': cargaHoraria,
      'link': link,
      'possuiCertificado': possuiCertificado,
    };
  }
}
