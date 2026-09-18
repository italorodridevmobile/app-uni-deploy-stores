import 'course.model.dart';
import 'education.model.dart';
import 'language.model.dart';
import 'professional_experience.model.dart';
import 'skill.model.dart';

class CareerProfileModel {
  /// Nome e e-mail não existem no `CareerProfileResponse` do backend: vêm do
  /// cadastro principal do colaborador (`ProfileService.dataProfile`) e o
  /// controller os sobrepõe aqui só para exibição.
  String? nomeCompleto;
  String? email;

  String? telefone;
  String? cidade;
  String? estado;
  String? linkedin;
  String? portfolio;
  String? github;
  String? outrosLinks;
  String? resumoProfissional;

  List<ProfessionalExperienceModel> experiencias;
  List<EducationModel> formacoes;
  List<CourseModel> cursos;
  List<SkillModel> competencias;
  List<LanguageModel> idiomas;

  CareerProfileModel({
    this.nomeCompleto,
    this.email,
    this.telefone,
    this.cidade,
    this.estado,
    this.linkedin,
    this.portfolio,
    this.github,
    this.outrosLinks,
    this.resumoProfissional,
    this.experiencias = const [],
    this.formacoes = const [],
    this.cursos = const [],
    this.competencias = const [],
    this.idiomas = const [],
  });

  /// Mapeia `CareerProfileResponse` do backend `career`.
  CareerProfileModel.fromJson(Map<String, dynamic> json)
    : nomeCompleto = null,
      email = null,
      telefone = json['professionalPhone'],
      cidade = json['city'],
      estado = json['state'],
      linkedin = json['linkedinUrl'],
      portfolio = json['portfolioUrl'],
      github = json['githubUrl'],
      outrosLinks = json['otherLinks'],
      resumoProfissional = json['professionalSummary'],
      experiencias = (json['experiences'] as List?)
              ?.map((e) => ProfessionalExperienceModel.fromJson(e))
              .toList() ??
          [],
      formacoes = (json['educations'] as List?)
              ?.map((e) => EducationModel.fromJson(e))
              .toList() ??
          [],
      cursos = (json['courses'] as List?)
              ?.map((e) => CourseModel.fromJson(e))
              .toList() ??
          [],
      competencias = (json['skills'] as List?)
              ?.map((e) => SkillModel.fromJson(e))
              .toList() ??
          [],
      idiomas = (json['languages'] as List?)
              ?.map((e) => LanguageModel.fromJson(e))
              .toList() ??
          [];

  Map<String, dynamic> toJson() {
    return {
      'professionalPhone': telefone,
      'city': cidade,
      'state': estado,
      'linkedinUrl': linkedin,
      'portfolioUrl': portfolio,
      'githubUrl': github,
      'otherLinks': outrosLinks,
      'professionalSummary': resumoProfissional,
      'experiences': experiencias.map((e) => e.toJson()).toList(),
      'educations': formacoes.map((e) => e.toJson()).toList(),
      'courses': cursos.map((e) => e.toJson()).toList(),
      'skills': competencias.map((e) => e.toJson()).toList(),
      'languages': idiomas.map((e) => e.toJson()).toList(),
    };
  }

  bool get hasPersonalDataFilled =>
      (nomeCompleto ?? '').isNotEmpty &&
      (email ?? '').isNotEmpty &&
      (telefone ?? '').isNotEmpty;

  /// Percentual (0-100) usado no hub do módulo para indicar quanto do
  /// currículo interno já foi preenchido. Cada seção pesa igualmente.
  int get completionPercentage {
    final checks = <bool>[
      hasPersonalDataFilled,
      (resumoProfissional ?? '').isNotEmpty,
      experiencias.isNotEmpty,
      formacoes.isNotEmpty,
      competencias.isNotEmpty,
      idiomas.isNotEmpty,
    ];

    final filled = checks.where((c) => c).length;
    return ((filled / checks.length) * 100).round();
  }
}
