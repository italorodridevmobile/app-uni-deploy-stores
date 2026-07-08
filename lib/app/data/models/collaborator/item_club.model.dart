class CategoryClubModel {
  final String nome;
  final List<EnterpriseClubModel> empresas;

  CategoryClubModel({required this.nome, required this.empresas});

  factory CategoryClubModel.fromJson(Map<String, dynamic> json) {
    return CategoryClubModel(
      nome: json['nome'],
      empresas: (json['empresas'] as List)
          .map((e) => EnterpriseClubModel.fromJson(e))
          .toList(),
    );
  }
}

class EnterpriseClubModel {
  final String? bg;
  final String nome;
  final List<String> beneficios;
  final List<String>? contatos;
  final String? instagram;

  EnterpriseClubModel({
    this.bg,
    required this.nome,
    required this.beneficios,
    this.contatos,
    this.instagram,
  });

  factory EnterpriseClubModel.fromJson(Map<String, dynamic> json) {
    return EnterpriseClubModel(
      bg: json['bg'],
      nome: json['nome'],
      beneficios: List<String>.from(json['beneficios'] ?? []),
      contatos: json['contatos'] != null
          ? List<String>.from(json['contatos'])
          : null,
      instagram: json['instagram'],
    );
  }
}