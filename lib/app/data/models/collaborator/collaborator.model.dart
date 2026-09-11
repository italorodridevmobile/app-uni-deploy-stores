import 'exam.model.dart';

class CollaboratorModel {
  final String cep;
  final String cidade;
  final String codUsuario;
  final String data;
  final String estado;
  final String matricula;
  final String nomeUsuario;
  final String numero;
  final String photo;
  final String rua;
  final String setorNome;
  final String telefone;
  final List<ExamModel> exams;

  CollaboratorModel({
    required this.cep,
    required this.cidade,
    required this.codUsuario,
    required this.data,
    required this.estado,
    required this.matricula,
    required this.nomeUsuario,
    required this.numero,
    required this.photo,
    required this.rua,
    required this.setorNome,
    required this.telefone,
    required this.exams,
  });

  factory CollaboratorModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CollaboratorModel(
      cep: json['cep'] ?? '',
      cidade: json['cidade'] ?? '',
      codUsuario: json['codUsuario'] ?? '',
      data: json['data'] ?? '',
      estado: json['estado'] ?? '',
      matricula: json['matricula'] ?? '',
      nomeUsuario: json['nomeUsuario'] ?? '',
      numero: json['numero'] ?? '',
      photo: json['photo'] ?? '',
      rua: json['rua'] ?? '',
      setorNome: json['setorNome'] ?? '',
      telefone: json['telefone'] ?? '',
      exams:
          (json['exams'] as List<dynamic>?)
              ?.map(
                (e) => ExamModel.fromJson(e),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cep': cep,
      'cidade': cidade,
      'codUsuario': codUsuario,
      'data': data,
      'estado': estado,
      'matricula': matricula,
      'nomeUsuario': nomeUsuario,
      'numero': numero,
      'photo': photo,
      'rua': rua,
      'setorNome': setorNome,
      'telefone': telefone,
      'exams':
          exams
              .map((e) => e.toJson())
              .toList(),
    };
  }
}