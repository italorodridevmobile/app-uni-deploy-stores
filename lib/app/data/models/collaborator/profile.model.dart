class ProfileModel {
  int? id;

  String? photo;
  String? codUsuario;
  String? nomeUsuario;
  String? nomeCompleto;
  String? cargo;
  String? dataNascimento;
  String? setorNome;
  String? telefone;
  String? matricula;
  String? bairro;
  String? cep;
  String? estado;
  String? cidade;
  String? rua;
  String? complemento;
  String? numero;
  String? data;

  ProfileModel({
    this.id,
    this.photo,
    this.codUsuario,
    this.nomeUsuario,
    this.nomeCompleto,
    this.cargo,
    this.dataNascimento,
    this.setorNome,
    this.telefone,
    this.matricula,
    this.cep,
    this.estado,
    this.cidade,
    this.rua,
    this.complemento,
    this.numero,
    this.data,
  });

  ProfileModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    photo = json['photo'];
    cargo = json['cargo'] ?? '******';
    dataNascimento = json['dataNascimento'] ?? '';
    codUsuario = json['codUsuario'];
    nomeUsuario = formatFirstName(json['nomeUsuario'] ?? '');
    nomeCompleto = json['nomeUsuario'] ?? '';
    setorNome = json['setorNome'];
    telefone = json['telefone'];
    matricula = json['matricula'];
    cep = json['cep'];
    bairro = json['bairro'];
    estado = json['estado'];
    cidade = json['cidade'];
    rua = json['rua'];
    numero = json['numero'];
    complemento = json['complemento'];
    data = json['data'];
  }

  ProfileModel.fromJsonCoop(Map<String, dynamic> json) {
    id = json['id'];
    cargo = json['position'] ?? '******';
    codUsuario = json['username'];
    nomeUsuario = formatFirstName(json['nome'] ?? '');
    nomeCompleto = json['nome'] ?? '';
    matricula = json['crm'];
    telefone = json['telefone'];
    cep = json['cep'];
    bairro = json['bairro'];
    estado = json['estado'];
    cidade = json['cidade'];
    rua = json['rua'];
    numero = json['numero'];
    complemento = json['complemento'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson['id'] = id;
    dataJson['photo'] = photo;
    dataJson['cargo'] = cargo;
    dataJson['codUsuario'] = codUsuario;
    dataJson['nomeUsuario'] = nomeUsuario;
    dataJson['nomeCompleto'] = nomeCompleto;
    dataJson['setorNome'] = setorNome;
    dataJson['telefone'] = telefone;
    dataJson['matricula'] = matricula;
    dataJson['cep'] = cep;
    dataJson['estado'] = estado;
    dataJson['cidade'] = cidade;
    dataJson['rua'] = rua;
    dataJson['numero'] = numero;
    dataJson['complemento'] = complemento;
    dataJson['bairro'] = bairro;
    dataJson['data'] = data;
    return dataJson;
  }
  
  String formatFirstName(String fullName) {
    if (fullName.trim().isEmpty) return '';

    String firstName = fullName.trim().split(' ').first;
    String firstLetter = firstName[0].toUpperCase();
    String rest = firstName.length > 1
        ? firstName.substring(1).toLowerCase()
        : '';

    return '$firstLetter$rest';
  }
}
