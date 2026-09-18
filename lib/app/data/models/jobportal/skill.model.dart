import '../../../modules/collaborator/jobportal/enums/skill_category.enum.dart';
import '../../../modules/collaborator/jobportal/enums/skill_level.enum.dart';

class SkillModel {
  /// Id do vínculo perfil↔competência (`CareerProfileSkill`), usado para
  /// remover/editar. É esse valor que vai no path de `DELETE /career/profile/skills/{id}`.
  String id;

  /// Id da competência no catálogo global (`tb_career_skill`). Reservado para
  /// uma futura tela de edição de nível.
  int? skillId;

  String nome;

  /// Categoria, nível e anos de experiência são opcionais: o colaborador
  /// pode simplesmente adicionar o nome da competência sem detalhar o resto.
  SkillCategoryEnum? categoria;
  SkillLevelEnum? nivel;
  int? anosExperiencia;

  SkillModel({
    required this.id,
    this.skillId,
    required this.nome,
    this.categoria,
    this.nivel,
    this.anosExperiencia,
  });

  /// Mapeia `CareerProfileSkillResponse` do backend `career`.
  SkillModel.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      skillId = json['skillId'],
      nome = json['skillName'] ?? '',
      categoria = json['category'] != null
          ? SkillCategoryEnum.fromKey(json['category'])
          : null,
      nivel = json['level'] != null ? SkillLevelEnum.fromKey(json['level']) : null,
      anosExperiencia = json['yearsOfExperience'];

  Map<String, dynamic> toJson() {
    return {
      'skillId': skillId,
      'level': nivel?.key,
      'yearsOfExperience': anosExperiencia,
    };
  }
}
