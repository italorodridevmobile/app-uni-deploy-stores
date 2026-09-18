import 'desired_position.model.dart';

class CareerInterestModel {
  List<String> areasInteresse;

  /// Setores de interesse — o backend expõe (`sectors`), mas a UI atual não
  /// edita; é reenviado como veio no `PUT`.
  List<String> setoresInteresse;

  List<DesiredPositionModel> cargosDesejados;
  bool abertoOportunidadesInternas;
  bool desejaReceberSugestoes;
  String? objetivosCarreira;

  CareerInterestModel({
    this.areasInteresse = const [],
    this.setoresInteresse = const [],
    this.cargosDesejados = const [],
    this.abertoOportunidadesInternas = true,
    this.desejaReceberSugestoes = true,
    this.objetivosCarreira,
  });

  /// Mapeia `CareerInterestResponse` do backend `career`. `desiredPositions` é
  /// `List<String>` no backend; aqui é embrulhado em `DesiredPositionModel`
  /// (id = titulo, client-only).
  CareerInterestModel.fromJson(Map<String, dynamic> json)
    : areasInteresse = (json['areas'] as List?)?.cast<String>() ?? [],
      setoresInteresse = (json['sectors'] as List?)?.cast<String>() ?? [],
      cargosDesejados = (json['desiredPositions'] as List?)
              ?.map((e) => DesiredPositionModel(
                    id: e.toString(),
                    titulo: e.toString(),
                  ))
              .toList() ??
          [],
      abertoOportunidadesInternas = json['openToOpportunities'] ?? true,
      desejaReceberSugestoes = json['wantsRecommendations'] ?? true,
      objetivosCarreira = json['careerObjective'];

  Map<String, dynamic> toJson() {
    return {
      'areas': areasInteresse,
      'sectors': setoresInteresse,
      'desiredPositions': cargosDesejados.map((e) => e.titulo).toList(),
      'openToOpportunities': abertoOportunidadesInternas,
      'wantsRecommendations': desejaReceberSugestoes,
      'careerObjective': objetivosCarreira,
    };
  }
}
