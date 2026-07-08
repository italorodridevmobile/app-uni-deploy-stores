class RewardModel {
  int? id;
  String? banner;
  String? title;
  String? descriptions;
  String? dateInit;
  String? dateFinal;
  int? price;
  int? stock;

  RewardModel({
    this.id,
    this.banner,
    this.title,
    this.descriptions,
    this.dateInit,
    this.dateFinal,
    this.price,
    this.stock,
  });

  RewardModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    banner = json['banner'];
    title = json['title'];
    descriptions = json['descriptions'];
    dateInit = json['dateInit'];
    dateFinal = json['dateFinal'];
    price = json['price'] ?? 0;
    stock = json['stock'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson['id'] = id;
    dataJson['banner'] = banner;
    dataJson['title'] = title;
    dataJson['descriptions'] = descriptions;
    dataJson['dateInit'] = dateInit;
    dataJson['dateFinal'] = dateFinal;
    dataJson['price'] = price;
    dataJson['stock'] = stock;
    return dataJson;
  }
}
