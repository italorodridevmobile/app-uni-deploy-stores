class MediaCategoryModel {
  int? id;
  String? label;
  String? category;
  String? type;

  MediaCategoryModel({this.id, this.label, this.category, this.type});

  MediaCategoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    label = json['label'];
    category = json['category'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson['id'] = id;
    dataJson['label'] = label;
    dataJson['category'] = category;
    dataJson['type'] = type;
    return dataJson;
  }
}
