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

  ProfessionalExperienceModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      empresa = json['empresa'],
      cargo = json['cargo'],
      area = json['area'],
      dataInicial = json['dataInicial'],
      dataFinal = json['dataFinal'],
      trabalhoAtualmente = json['trabalhoAtualmente'] ?? false,
      principaisAtividades = json['principaisAtividades'] ?? '',
      principaisResultados = json['principaisResultados'];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'empresa': empresa,
      'cargo': cargo,
      'area': area,
      'dataInicial': dataInicial,
      'dataFinal': dataFinal,
      'trabalhoAtualmente': trabalhoAtualmente,
      'principaisAtividades': principaisAtividades,
      'principaisResultados': principaisResultados,
    };
  }
}
