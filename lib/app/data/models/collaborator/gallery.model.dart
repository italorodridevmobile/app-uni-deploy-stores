import 'dart:convert';

class GalleryModel {
  final int id;
  final String title;
  final String text;
  final DateTime datePublication;
  final String bigPhotoUrl;
  final String? titleCategory;
  final List<GalleryPhoto> photos;

  GalleryModel({
    required this.id,
    required this.title,
    required this.text,
    required this.datePublication,
    required this.bigPhotoUrl,
    this.titleCategory,
    required this.photos
  });

  GalleryModel copyWith({
    int? id,
    String? title,
    String? text,
    DateTime? datePublication,
    String? bigPhotoUrl,
    String? titleCategory,
    List<GalleryPhoto>? photos
  }) {
    return GalleryModel(
      id: id ?? this.id,
      title: title ?? this.title,
      text: text ?? this.text,
      datePublication: datePublication ?? this.datePublication,
      bigPhotoUrl: bigPhotoUrl ?? this.bigPhotoUrl,
      titleCategory: titleCategory ?? this.titleCategory,
      photos: photos ?? this.photos
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'titulo': title,
      'texto': text,
      'data': datePublication.toIso8601String(),
      'fotoGrande': bigPhotoUrl,
      'tituloCategoria': titleCategory,
      'galeriaFotos': photos.map((x) => x.toMap()).toList(),
    };
  }

  factory GalleryModel.fromMap(Map<String, dynamic> map) {
    return GalleryModel(
      id: map['id'] as int,
      title: map['titulo'] as String,
      text: map['texto'] as String,
      datePublication: DateTime.parse(map['data'] as String),
      bigPhotoUrl: map['fotoGrande'] as String,
      titleCategory: map['tituloCategoria'] != null ? map['tituloCategoria'] as String : null,
      photos: List<GalleryPhoto>.from((map['galeriaFotos']).map<GalleryPhoto>((x) => GalleryPhoto.fromMap(x as Map<String,dynamic>),),),
    );
  }

  String toJson() => json.encode(toMap());

  factory GalleryModel.fromJson(String source) => GalleryModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'GalleryModel(id: $id, title: $title, text: $text, datePublication: $datePublication, bigPhotoUrl: $bigPhotoUrl, titleCategory: $titleCategory)';
  }

  @override
  bool operator ==(covariant GalleryModel other) {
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

class GalleryPhoto {
  final int id;
  final String photo;

  GalleryPhoto({
    required this.id,
    required this.photo,
  });

  GalleryPhoto copyWith({
    int? id,
    String? photo,
  }) {
    return GalleryPhoto(
      id: id ?? this.id,
      photo: photo ?? this.photo,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'foto': photo,
    };
  }

  factory GalleryPhoto.fromMap(Map<String, dynamic> map) {
    return GalleryPhoto(
      id: map['id'] as int,
      photo: map['foto'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory GalleryPhoto.fromJson(String source) => GalleryPhoto.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'GalleryPhoto(id: $id, photo: $photo)';

  @override
  bool operator ==(covariant GalleryPhoto other) {
    if (identical(this, other)) return true;
  
    return 
      other.id == id &&
      other.photo == photo;
  }

  @override
  int get hashCode => id.hashCode ^ photo.hashCode;
}
