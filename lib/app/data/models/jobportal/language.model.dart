import '../../../modules/collaborator/jobportal/enums/language_level.enum.dart';

class LanguageModel {
  String id;
  String idioma;
  LanguageLevelEnum nivel;

  LanguageModel({
    required this.id,
    required this.idioma,
    this.nivel = LanguageLevelEnum.basico,
  });

  LanguageModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      idioma = json['idioma'],
      nivel = LanguageLevelEnum.fromKey(json['nivel'] ?? '');

  Map<String, dynamic> toJson() {
    return {'id': id, 'idioma': idioma, 'nivel': nivel.key};
  }
}
