class PaginationModel {
  List<dynamic>? content;
  bool? last;
  bool? first;
  int? totalPages;
  int? totalElements;
  int? size;

  PaginationModel({
    this.content,
    this.last,
    this.first,
    this.totalElements,
    this.totalPages,
    this.size
  });

  PaginationModel.fromJson(Map<String, dynamic> json) {
    content: json['content'];
    last = json['last'] ?? false;
    first = json['first'] ?? false;
    totalPages = json['totalPages'] ?? 0;
    totalElements = json['totalElements'] ?? 0;
    size = json['size'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['content'] = content;
    data['last'] = last;
    data['first'] = first;
    data['totalPages'] = totalPages;
    data['totalElements'] = totalElements;
    data['size'] = size;
    return data;
  }
}
