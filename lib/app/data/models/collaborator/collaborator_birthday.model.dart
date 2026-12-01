class CollaboratorBirthDayModel {
  int? id;
  String? codUsuario;
  String? nomeUsuario;
  String? setorNome;
  String? cargo;
  String? photo;

  CollaboratorBirthDayModel({
    this.id,
    this.codUsuario,
    this.nomeUsuario,
    this.setorNome,
    this.cargo,
    this.photo,
  });

  CollaboratorBirthDayModel.fromJson(Map<String, dynamic> json) {
    codUsuario = json['codUsuario'];
    nomeUsuario = json['nomeUsuario'];
    setorNome = json['setorNome'];
    cargo = json['cargo'];
    photo = json['photo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['codUsuario'] = codUsuario;
    data['nomeUsuario'] = nomeUsuario;
    data['setorNome'] = setorNome;
    data['cargo'] = cargo;
    data['photo'] = photo;
    return data;
  }
}
