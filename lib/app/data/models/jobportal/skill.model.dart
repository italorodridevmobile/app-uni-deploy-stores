import '../../../modules/collaborator/jobportal/enums/skill_category.enum.dart';
import '../../../modules/collaborator/jobportal/enums/skill_level.enum.dart';

class SkillModel {
  String id;
  String nome;

  /// Categoria, nível e anos de experiência são opcionais: o colaborador
  /// pode simplesmente adicionar o nome da competência sem detalhar o resto.
  SkillCategoryEnum? categoria;
  SkillLevelEnum? nivel;
  int? anosExperiencia;

  SkillModel({
    required this.id,
    required this.nome,
    this.categoria,
    this.nivel,
    this.anosExperiencia,
  });

  SkillModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      nome = json['nome'],
      categoria = json['categoria'] != null
          ? SkillCategoryEnum.fromKey(json['categoria'])
          : null,
      nivel = json['nivel'] != null ? SkillLevelEnum.fromKey(json['nivel']) : null,
      anosExperiencia = json['anosExperiencia'];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'categoria': categoria?.key,
      'nivel': nivel?.key,
      'anosExperiencia': anosExperiencia,
    };
  }
}
