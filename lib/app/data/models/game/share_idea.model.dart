class ShareIdeaModel {
  int? id;
  String? name;
  String? opinion;
  String? sector;
  bool? anonymous;

  ShareIdeaModel({
    this.id,
    this.name,
    this.opinion,
    this.sector,
    this.anonymous,
  });

  ShareIdeaModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    opinion = json['opinion'];
    sector = json['sector'];
    anonymous = json['anonymous'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['opinion'] = opinion;
    data['sector'] = sector;
    data['anonymous'] = anonymous;
    return data;
  }
}
