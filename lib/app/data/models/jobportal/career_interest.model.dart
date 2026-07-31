import 'desired_position.model.dart';

class CareerInterestModel {
  List<String> areasInteresse;
  List<DesiredPositionModel> cargosDesejados;
  bool abertoOportunidadesInternas;
  bool desejaReceberSugestoes;
  String? objetivosCarreira;

  CareerInterestModel({
    this.areasInteresse = const [],
    this.cargosDesejados = const [],
    this.abertoOportunidadesInternas = true,
    this.desejaReceberSugestoes = true,
    this.objetivosCarreira,
  });

  CareerInterestModel.fromJson(Map<String, dynamic> json)
    : areasInteresse = json['areasInteresse'] != null
          ? List<String>.from(json['areasInteresse'])
          : [],
      cargosDesejados = json['cargosDesejados'] != null
          ? List<DesiredPositionModel>.from(
              (json['cargosDesejados'] as List).map(
                (e) => DesiredPositionModel.fromJson(e),
              ),
            )
          : [],
      abertoOportunidadesInternas = json['abertoOportunidadesInternas'] ?? true,
      desejaReceberSugestoes = json['desejaReceberSugestoes'] ?? true,
      objetivosCarreira = json['objetivosCarreira'];

  Map<String, dynamic> toJson() {
    return {
      'areasInteresse': areasInteresse,
      'cargosDesejados': cargosDesejados.map((e) => e.toJson()).toList(),
      'abertoOportunidadesInternas': abertoOportunidadesInternas,
      'desejaReceberSugestoes': desejaReceberSugestoes,
      'objetivosCarreira': objetivosCarreira,
    };
  }
}
