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
  final int? id;
  final String? bg;
  final String? bg_url;
  final String nome;
  final List<String> beneficios;
  final List<String>? contatos;
  final String? instagram;
  final String? categoria;
  final String? endereco;
  final List<String>? links;

  EnterpriseClubModel({
    this.id,
    this.bg,
    this.bg_url,
    required this.nome,
    required this.beneficios,
    this.contatos,
    this.instagram,
    this.categoria,
    this.endereco,
    this.links
  });

  factory EnterpriseClubModel.fromJson(Map<String, dynamic> json) {
    return EnterpriseClubModel(
      id: json['id'],
      bg: json['bg'],
      bg_url: json['bg_url'],
      nome: json['nome'],
      instagram: json['instagram'],
      categoria: json['categoria'],
      endereco: json['endereco'],
      beneficios: List<String>.from(json['beneficios'] ?? []),
      contatos: List<String>.from(json['contatos'] ?? []),
      links: List<String>.from(json['links'] ?? []),
    );
  }
}