import 'career_interest.model.dart';
import 'career_profile.model.dart';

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

class CoordinatorTalentsModel {
  bool coordenador;
  String? setor;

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
