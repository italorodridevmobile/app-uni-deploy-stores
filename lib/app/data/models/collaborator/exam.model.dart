class ExamModel {
  String? codUsuario;
  String? nome;
  String? tipoExame;
  String? proximoPeriodo;
  String? statusVencimento;
  String? medicoResponsavel;
  String? postoTrabalho;

  ExamModel({
    this.codUsuario,
    this.nome,
    this.tipoExame,
    this.proximoPeriodo,
    this.statusVencimento,
    this.medicoResponsavel,
    this.postoTrabalho,
  });

  ExamModel.fromJson(Map<String, dynamic> json) {
    codUsuario = json['codUsuario'];
    nome = json['nome'];
    tipoExame = json['tipoExame'];
    proximoPeriodo = json['proximoPeriodo'];
    statusVencimento = json['statusVencimento'];
    medicoResponsavel = json['medicoResponsavel'];
    postoTrabalho = json['postoTrabalho'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['codUsuario'] = codUsuario;
    data['nome'] = nome;
    data['tipoExame'] = tipoExame;
    data['proximoPeriodo'] = proximoPeriodo;
    data['statusVencimento'] = statusVencimento;
    data['medicoResponsavel'] = medicoResponsavel;
    data['postoTrabalho'] = postoTrabalho;
    return data;
  }
}
