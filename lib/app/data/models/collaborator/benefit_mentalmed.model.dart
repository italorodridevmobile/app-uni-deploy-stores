class BenefitMentalMedModel {
  int? id;
  String? img;
  String? title;
  String? description;

  BenefitMentalMedModel({this.id, this.img, this.title, this.description});

  BenefitMentalMedModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    img = json['img'];
    title = json['title'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataJson = {};
    dataJson["title"] = title;
    dataJson['id'] = id;
    dataJson['description'] = description;
    return dataJson;
  }
}
