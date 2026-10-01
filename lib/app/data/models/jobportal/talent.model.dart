import 'career_interest.model.dart';
import 'career_profile.model.dart';

/// Colaborador do banco de talentos internos.
/// Mapeia `TalentSearchResponse` do backend `career`.
class TalentModel {
  String userId;
  String? nome;
  String? cargoAtual;
  String? setorAtual;
  bool abertoOportunidades;
  List<String> competencias;
  List<String> cargosDesejados;

  TalentModel({
    required this.userId,
    this.nome,
    this.cargoAtual,
    this.setorAtual,
    this.abertoOportunidades = false,
    this.competencias = const [],
    this.cargosDesejados = const [],
  });

  TalentModel.fromJson(Map<String, dynamic> json)
    : userId = (json['userId'] ?? '').toString(),
      nome = json['name'],
      cargoAtual = json['currentPosition'],
      setorAtual = json['currentSector'],
      abertoOportunidades = json['openToOpportunities'] ?? false,
      competencias = ((json['skills'] ?? []) as List).cast<String>(),
      cargosDesejados = ((json['desiredPositions'] ?? []) as List)
          .cast<String>();
}

/// Talentos interessados na área do coordenador logado.
/// Mapeia `CoordinatorTalentsResponse` (`GET /career/coordinator/talents`).
class CoordinatorTalentsModel {
  bool coordenador;
  String? setor;

  /// Área de interesse -> talentos interessados nela.
  Map<String, List<TalentModel>> talentosPorArea;

  CoordinatorTalentsModel({
    this.coordenador = false,
    this.setor,
    this.talentosPorArea = const {},
  });

  CoordinatorTalentsModel.fromJson(Map<String, dynamic> json)
    : coordenador = json['coordinator'] ?? false,
      setor = json['sector'],
      talentosPorArea = {
        for (final area in (json['areas'] ?? []) as List)
          (area['area'] ?? '').toString(): ((area['talents'] ?? []) as List)
              .map((e) => TalentModel.fromJson(e))
              .toList(),
      };
}

/// Currículo interno de um talento, visto pelo coordenador.
/// Mapeia `TalentDetailsResponse` (`GET /career/coordinator/talents/{userId}`).
class TalentCurriculumModel {
  String userId;
  String? nome;
  String? cargoAtual;
  String? setorAtual;
  CareerProfileModel? perfil;
  CareerInterestModel? interesses;

  TalentCurriculumModel({
    required this.userId,
    this.nome,
    this.cargoAtual,
    this.setorAtual,
    this.perfil,
    this.interesses,
  });

  TalentCurriculumModel.fromJson(Map<String, dynamic> json)
    : userId = (json['userId'] ?? '').toString(),
      nome = json['name'],
      cargoAtual = json['currentPosition'],
      setorAtual = json['currentSector'],
      perfil = json['profile'] != null
          ? CareerProfileModel.fromJson(json['profile'])
          : null,
      interesses = json['interest'] != null
          ? CareerInterestModel.fromJson(json['interest'])
          : null;
}
