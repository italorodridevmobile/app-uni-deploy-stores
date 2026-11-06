import '../../../modules/collaborator/jobportal/enums/skill_category.enum.dart';
import '../../../modules/collaborator/jobportal/enums/skill_level.enum.dart';

class SkillModel {
  String id;

  int? skillId;

  String nome;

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
