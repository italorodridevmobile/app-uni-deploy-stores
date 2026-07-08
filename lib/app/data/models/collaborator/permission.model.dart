class PermissionModel {
  final int id;
  final String title;

  PermissionModel({required this.id, required this.title});

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(id: json['id'] ?? 0, title: json['title'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title};
  }
}
