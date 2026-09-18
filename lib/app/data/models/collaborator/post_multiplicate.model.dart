class PostMultiplicateModel {
  int? id;
  String? title;
  String? category;
  String? description;
  String? type;
  String? bg;
  String? time;
  bool? isLive;
  bool? emphasis;
  String? url;
  String? date;
  String? status;

  PostMultiplicateModel({
    this.id,
    this.title,
    this.category,
    this.description,
    this.type,
    this.bg,
    this.time,
    this.isLive,
    this.emphasis,
    this.url,
    this.date,
  });

  PostMultiplicateModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    category = json['category'];
    type = json['type'];
    time = json['time'];
    url = json['url'];
    isLive = json['isLive'];
    bg = json['bg'];
    emphasis = json['emphasis'];
    date = json['date'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson['id'] = id;
    dataJson['title'] = title;
    dataJson['category'] = category;
    dataJson['description'] = description;
    dataJson['type'] = type;
    dataJson['bg'] = bg;
    dataJson['time'] = time;
    dataJson['isLive'] = isLive;
    dataJson['emphasis'] = emphasis;
    dataJson['url'] = url;
    dataJson['date'] = date;
    dataJson['status'] = status;
    return dataJson;
  }
}
