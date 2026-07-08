
import 'dart:convert';

class GalleryResumedModel {
  final int id;
  final String title;
  final DateTime date;
  final String smallPhotoUrl;
  final String? titleCategory;

  GalleryResumedModel({
    required this.id,
    required this.title,
    required this.date,
    required this.smallPhotoUrl,
    required this.titleCategory,
  });

  GalleryResumedModel copyWith({
    int? id,
    String? title,
    DateTime? date,
    String? smallPhotoUrl,
    String? titleCategory,
  }) {
    return GalleryResumedModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      smallPhotoUrl: smallPhotoUrl ?? this.smallPhotoUrl,
      titleCategory: titleCategory
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'titulo': title,
      'data': date.toIso8601String(),
      'fotoPequena': smallPhotoUrl,
    };
  }

  factory GalleryResumedModel.fromMap(Map<String, dynamic> map) {
    return GalleryResumedModel(
      id: map['id'] as int,
      title: map['titulo'] as String,
      date: DateTime.parse(map['data'] as String),
      smallPhotoUrl: map['fotoPequena'] as String,
      titleCategory: map['tituloCategoria'] as String
    );
  }

  String toJson() => json.encode(toMap());

  factory GalleryResumedModel.fromJson(String source) => GalleryResumedModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'GalleryResumedModel(id: $id, title: $title, date: $date, smallPhotoUrl: $smallPhotoUrl, titleCategory: $titleCategory)';
  }

  @override
  bool operator ==(covariant GalleryResumedModel other) {
    if (identical(this, other)) return true;
  
    return 
      other.id == id &&
      other.title == title &&
      other.date == date &&
      other.smallPhotoUrl == smallPhotoUrl;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      title.hashCode ^
      date.hashCode ^
      smallPhotoUrl.hashCode;
  }
}
