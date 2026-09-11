class ConquestUserModel {
  int? id;
  String? title;
  String? photo;
  String? description;
  String? type;
  String? userId;

  ConquestUserModel({
    this.id,
    this.title,
    this.photo,
    this.description,
    this.type,
    this.userId,
  });

  ConquestUserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    photo = json['photo'];
    type = json['type'];
    userId = json['userId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['photo'] = photo;
    data['type'] = type;
    data['userId'] = userId;
    return data;
  }
}
