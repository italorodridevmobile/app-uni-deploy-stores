class CentralDownloadModel {
  int? id;
  String? title;
  String? description;
  String? url;
  bool? isMovie;

  CentralDownloadModel({
    this.id,
    this.title,
    this.description,
    this.url,
    this.isMovie,
  });

  CentralDownloadModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    url = json['url'];
    isMovie = json['isMovie'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['url'] = url;
    data['isMovie'] = isMovie;
    return data;
  }
}
