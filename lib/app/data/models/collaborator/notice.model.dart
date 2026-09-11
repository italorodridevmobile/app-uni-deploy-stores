import 'dart:convert';


class NoticeModel {
  final int id;
  final String title;
  final String text;
  final DateTime datePublication;
  final String bigPhotoUrl;
  final String? titleCategory;

  NoticeModel({
    required this.id,
    required this.title,
    required this.text,
    required this.datePublication,
    required this.bigPhotoUrl,
    this.titleCategory,
  });

  NoticeModel copyWith({
    int? id,
    String? title,
    String? text,
    DateTime? datePublication,
    String? bigPhotoUrl,
    String? titleCategory,
  }) {
    return NoticeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      text: text ?? this.text,
      datePublication: datePublication ?? this.datePublication,
      bigPhotoUrl: bigPhotoUrl ?? this.bigPhotoUrl,
      titleCategory: titleCategory ?? this.titleCategory,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'titulo': title,
      'texto': text,
      'dataPublicacao': datePublication.toIso8601String(),
      'fotoGrande': bigPhotoUrl,
      'tituloCategoria': titleCategory,
    };
  }

  factory NoticeModel.fromMap(Map<String, dynamic> map) {
    return NoticeModel(
      id: map['id'] as int,
      title: map['titulo'] as String,
      text: map['texto'] as String,
      datePublication: DateTime.parse(map['dataPublicacao'] as String),
      bigPhotoUrl: map['fotoGrande'] as String,
      titleCategory: map['tituloCategoria'] != null ? map['tituloCategoria'] as String : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory NoticeModel.fromJson(String source) => NoticeModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'NoticeModel(id: $id, title: $title, text: $text, datePublication: $datePublication, bigPhotoUrl: $bigPhotoUrl, titleCategory: $titleCategory)';
  }

  @override
  bool operator ==(covariant NoticeModel other) {
    if (identical(this, other)) return true;
  
    return 
      other.id == id &&
      other.title == title &&
      other.text == text &&
      other.datePublication == datePublication &&
      other.bigPhotoUrl == bigPhotoUrl &&
      other.titleCategory == titleCategory;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      title.hashCode ^
      text.hashCode ^
      datePublication.hashCode ^
      bigPhotoUrl.hashCode ^
      titleCategory.hashCode;
  }
}
