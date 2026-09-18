class ProfessionalExperienceModel {
  String id;
  String empresa;
  String cargo;
  String area;

  /// Datas no formato ISO 8601 (yyyy-MM-dd).
  String dataInicial;
  String? dataFinal;
  bool trabalhoAtualmente;
  String principaisAtividades;
  String? principaisResultados;

  ProfessionalExperienceModel({
    required this.id,
    required this.empresa,
    required this.cargo,
    required this.area,
    required this.dataInicial,
    this.dataFinal,
    this.trabalhoAtualmente = false,
    required this.principaisAtividades,
    this.principaisResultados,
  });

  /// Mapeia `CareerExperienceResponse` do backend `career`.
  ProfessionalExperienceModel.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      empresa = json['company'] ?? '',
      cargo = json['position'] ?? '',
      area = json['area'] ?? '',
      dataInicial = json['startDate'] ?? '',
      dataFinal = json['endDate'],
      trabalhoAtualmente = json['current'] ?? false,
      principaisAtividades = json['description'] ?? '',
      principaisResultados = json['mainResults'];

  Map<String, dynamic> toJson() {
    return {
      'company': empresa,
      'position': cargo,
      'area': area,
      'startDate': dataInicial,
      'endDate': dataFinal,
      'current': trabalhoAtualmente,
      'description': principaisAtividades,
      'mainResults': principaisResultados,
    };
  }
}
