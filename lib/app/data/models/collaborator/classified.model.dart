class ClassifiedCategoryModel {
  String? code;
  String? description;

  ClassifiedCategoryModel({this.code, this.description});

  ClassifiedCategoryModel.fromJson(Map<String, dynamic> json) {
    code = json['codigo'];
    description = json['descricao'];
  }
}

class ClassifiedPhotoModel {
  int? id;
  int? order;
  String? url;

  ClassifiedPhotoModel({this.id, this.order, this.url});

  ClassifiedPhotoModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    order = json['ordem'];
    url = json['url'];
  }
}

class ClassifiedSummaryModel {
  int? id;
  String? title;
  String? category;
  String? categoryDescription;
  String? authorName;
  String? status;
  String? coverPhotoUrl;
  String? createdAt;

  ClassifiedSummaryModel({
    this.id,
    this.title,
    this.category,
    this.categoryDescription,
    this.authorName,
    this.status,
    this.coverPhotoUrl,
    this.createdAt,
  });

  ClassifiedSummaryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['titulo'];
    category = json['categoria'];
    categoryDescription = json['categoriaDescricao'];
    authorName = json['autorNome'];
    status = json['status'];
    coverPhotoUrl = json['fotoCapaUrl'];
    createdAt = json['createdAt'];
  }
}

class ClassifiedModel {
  int? id;
  String? title;
  String? category;
  String? categoryDescription;
  String? contact;
  String? description;
  String? authorName;
  bool isAuthor = false;
  String? status;
  String? rejectionReason;
  String? createdAt;
  String? updatedAt;
  List<ClassifiedPhotoModel> photos = [];

  ClassifiedModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['titulo'];
    category = json['categoria'];
    categoryDescription = json['categoriaDescricao'];
    contact = json['contato'];
    description = json['descricao'];
    authorName = json['autorNome'];
    isAuthor = json['souAutor'] == true;
    status = json['status'];
    rejectionReason = json['motivoReprovacao'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    photos = (json['fotos'] as List? ?? [])
        .map((e) => ClassifiedPhotoModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
