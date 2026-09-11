class CommentPostModel {
  int? id;
  String? postId;
  String? content;
  String? createdAt;
  String? status;
  AuthorPostFeedModel? author;

  CommentPostModel({
    this.id,
    this.postId,
    this.content,
    this.createdAt,
    this.status,
    this.author,
  });

  /// Parsing tolerante: nenhum campo com tipo inesperado pode lançar exceção
  /// (isso travava o carregamento/envio de comentários).
  CommentPostModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    id = rawId is int ? rawId : int.tryParse('${rawId ?? ''}');
    postId = json['postId']?.toString();
    content = json['content']?.toString();
    createdAt = json['createdAt']?.toString();
    status = json['status']?.toString();
    final rawAuthor = json['author'];
    author = rawAuthor is Map
        ? AuthorPostFeedModel.fromJson(Map<String, dynamic>.from(rawAuthor))
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['postId'] = postId;
    data['content'] = content;
    data['createdAt'] = createdAt;
    data['status'] = status;
    data['author'] = AuthorPostFeedModel(
      name: author?.name,
      userId: author?.userId,
    ).toJson();
    return data;
  }
}

class AuthorPostFeedModel {
  /// user_id da origem (VARCHAR no backend) — sempre tratado como texto.
  String? userId;
  String? name;

  AuthorPostFeedModel({this.userId, this.name});

  AuthorPostFeedModel.fromJson(Map<String, dynamic> json) {
    userId = json['userId']?.toString();
    name = json['name']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['userId'] = userId;
    data['name'] = name;
    return data;
  }
}

class SendCommentModel {
  String? content;

  SendCommentModel({this.content});

  SendCommentModel.fromJson(Map<String, dynamic> json) {
    content = json['content'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['content'] = content;
    return data;
  }
}


