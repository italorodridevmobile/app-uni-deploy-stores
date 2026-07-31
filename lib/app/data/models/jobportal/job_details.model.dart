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

  JobDetailsModel.fromJson(Map<String, dynamic> json)
    : job = InternalJobModel.fromJson(json['job']),
      jornada = json['jornada'],
      descricaoCompleta = json['descricaoCompleta'],
      responsabilidades = json['responsabilidades'] != null
          ? List<String>.from(json['responsabilidades'])
          : [],
      requisitosObrigatorios = json['requisitosObrigatorios'] != null
          ? List<String>.from(json['requisitosObrigatorios'])
          : [],
      requisitosDesejaveis = json['requisitosDesejaveis'] != null
          ? List<String>.from(json['requisitosDesejaveis'])
          : [],
      formacaoNecessaria = json['formacaoNecessaria'],
      competenciasDesejadas = json['competenciasDesejadas'] != null
          ? List<String>.from(json['competenciasDesejadas'])
          : [],
      informacoesAdicionais = json['informacoesAdicionais'];

  Map<String, dynamic> toJson() {
    return {
      'job': job.toJson(),
      'jornada': jornada,
      'descricaoCompleta': descricaoCompleta,
      'responsabilidades': responsabilidades,
      'requisitosObrigatorios': requisitosObrigatorios,
      'requisitosDesejaveis': requisitosDesejaveis,
      'formacaoNecessaria': formacaoNecessaria,
      'competenciasDesejadas': competenciasDesejadas,
      'informacoesAdicionais': informacoesAdicionais,
    };
  }
}
