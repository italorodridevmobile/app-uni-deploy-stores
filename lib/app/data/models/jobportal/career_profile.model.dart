import 'course.model.dart';
import 'education.model.dart';
import 'language.model.dart';
import 'professional_experience.model.dart';
import 'skill.model.dart';

class CareerProfileModel {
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

  CareerProfileModel.fromJson(Map<String, dynamic> json)
    : nomeCompleto = json['nomeCompleto'],
      email = json['email'],
      telefone = json['telefone'],
      cidade = json['cidade'],
      estado = json['estado'],
      linkedin = json['linkedin'],
      portfolio = json['portfolio'],
      github = json['github'],
      outrosLinks = json['outrosLinks'],
      resumoProfissional = json['resumoProfissional'],
      experiencias = json['experiencias'] != null
          ? List<ProfessionalExperienceModel>.from(
              (json['experiencias'] as List).map(
                (e) => ProfessionalExperienceModel.fromJson(e),
              ),
            )
          : [],
      formacoes = json['formacoes'] != null
          ? List<EducationModel>.from(
              (json['formacoes'] as List).map((e) => EducationModel.fromJson(e)),
            )
          : [],
      cursos = json['cursos'] != null
          ? List<CourseModel>.from(
              (json['cursos'] as List).map((e) => CourseModel.fromJson(e)),
            )
          : [],
      competencias = json['competencias'] != null
          ? List<SkillModel>.from(
              (json['competencias'] as List).map((e) => SkillModel.fromJson(e)),
            )
          : [],
      idiomas = json['idiomas'] != null
          ? List<LanguageModel>.from(
              (json['idiomas'] as List).map((e) => LanguageModel.fromJson(e)),
            )
          : [];

  Map<String, dynamic> toJson() {
    return {
      'nomeCompleto': nomeCompleto,
      'email': email,
      'telefone': telefone,
      'cidade': cidade,
      'estado': estado,
      'linkedin': linkedin,
      'portfolio': portfolio,
      'github': github,
      'outrosLinks': outrosLinks,
      'resumoProfissional': resumoProfissional,
      'experiencias': experiencias.map((e) => e.toJson()).toList(),
      'formacoes': formacoes.map((e) => e.toJson()).toList(),
      'cursos': cursos.map((e) => e.toJson()).toList(),
      'competencias': competencias.map((e) => e.toJson()).toList(),
      'idiomas': idiomas.map((e) => e.toJson()).toList(),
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
