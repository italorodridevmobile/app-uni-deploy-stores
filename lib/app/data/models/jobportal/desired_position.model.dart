class DesiredPositionModel {
  String id;
  String titulo;

  DesiredPositionModel({required this.id, required this.titulo});

  DesiredPositionModel.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      titulo = json['titulo'];

  Map<String, dynamic> toJson() {
    return {'id': id, 'titulo': titulo};
  }
}
