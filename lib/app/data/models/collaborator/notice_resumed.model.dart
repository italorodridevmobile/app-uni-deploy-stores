// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class NoticeResumedModel {
  final int id;
  final String title;
  final DateTime datePublication;
  final String smallPhotoUrl;
  final String? titleCategory;

  NoticeResumedModel({
    required this.id,
    required this.title,
    required this.datePublication,
    required this.smallPhotoUrl,
    required this.titleCategory,
  });

  NoticeResumedModel copyWith({
    int? id,
    String? title,
    DateTime? datePublication,
    String? smallPhotoUrl,
    String? titleCategory,
  }) {
    return NoticeResumedModel(
      id: id ?? this.id,
      title: title ?? this.title,
      datePublication: datePublication ?? this.datePublication,
      smallPhotoUrl: smallPhotoUrl ?? this.smallPhotoUrl,
      titleCategory: titleCategory
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'titulo': title,
      'dataPublicacao': datePublication.toIso8601String(),
      'fotoPequena': smallPhotoUrl,
    };
  }

  factory NoticeResumedModel.fromMap(Map<String, dynamic> map) {
    return NoticeResumedModel(
      id: map['id'] as int,
      title: map['titulo'] as String,
      datePublication: DateTime.parse(map['dataPublicacao'] as String),
      smallPhotoUrl: map['fotoPequena'] as String,
      titleCategory: map['tituloCategoria'] as String
    );
  }

  String toJson() => json.encode(toMap());

  factory NoticeResumedModel.fromJson(String source) => NoticeResumedModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'NoticeResumedModel(id: $id, title: $title, datePublication: $datePublication, smallPhotoUrl: $smallPhotoUrl, titleCategory: $titleCategory)';
  }

  @override
  bool operator ==(covariant NoticeResumedModel other) {
    if (identical(this, other)) return true;
  
    return 
      other.id == id &&
      other.title == title &&
      other.datePublication == datePublication &&
      other.smallPhotoUrl == smallPhotoUrl;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      title.hashCode ^
      datePublication.hashCode ^
      smallPhotoUrl.hashCode;
  }
}
