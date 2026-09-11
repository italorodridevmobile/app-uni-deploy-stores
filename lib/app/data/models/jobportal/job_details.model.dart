import 'internal_job.model.dart';

class JobDetailsModel {
  InternalJobModel job;
  String? jornada;
  String? descricaoCompleta;
  List<String> responsabilidades;
  List<String> requisitosObrigatorios;
  List<String> requisitosDesejaveis;
  String? formacaoNecessaria;
  List<String> competenciasDesejadas;
  String? informacoesAdicionais;

  JobDetailsModel({
    required this.job,
    this.jornada,
    this.descricaoCompleta,
    this.responsabilidades = const [],
    this.requisitosObrigatorios = const [],
    this.requisitosDesejaveis = const [],
    this.formacaoNecessaria,
    this.competenciasDesejadas = const [],
    this.informacoesAdicionais,
  });

  /// Mapeia o `JobDetailsResponse` FLAT do backend `career`. Os blocos de texto
  /// (`responsibilities`, `requiredRequirements`, ...) vêm como String única e
  /// são quebrados por linha para a UI de bullets.
  JobDetailsModel.fromJson(Map<String, dynamic> json)
    : job = InternalJobModel.fromFlatDetails(json),
      jornada = json['workSchedule'],
      descricaoCompleta = json['description'],
      responsabilidades = _splitLines(json['responsibilities']),
      requisitosObrigatorios = _splitLines(json['requiredRequirements']),
      requisitosDesejaveis = _splitLines(json['desiredRequirements']),
      formacaoNecessaria = json['requiredEducation'],
      competenciasDesejadas = (json['desiredSkills'] as List?)
              ?.map((e) => (e['name'] ?? '').toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
      informacoesAdicionais = null;

  static List<String> _splitLines(dynamic value) {
    if (value == null) return const [];
    final text = value.toString().trim();
    if (text.isEmpty) return const [];
    return text
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'job': job.toJson(),
      'workSchedule': jornada,
      'description': descricaoCompleta,
      'responsibilities': responsabilidades.join('\n'),
      'requiredRequirements': requisitosObrigatorios.join('\n'),
      'desiredRequirements': requisitosDesejaveis.join('\n'),
      'requiredEducation': formacaoNecessaria,
      'desiredSkills': competenciasDesejadas.map((e) => {'name': e}).toList(),
    };
  }
}
