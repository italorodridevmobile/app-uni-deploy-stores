class PostFeedModel {
  String? id;
  String? type;
  String? title;
  String? text;
  String? category;
  String? publishedAt;
  String? thumbnail;
  String? coverImage;
  List<dynamic>? images;

  /// Hashtags derivadas do título (ex.: #CAMPANHA, #DE, #VACINACAO).
  List<String>? tags;
  int? imageCount;
  int? likeCount;
  int? commentCount;
  bool? likedByCurrentUser;

  PostFeedModel({
    this.id,
    this.type,
    this.title,
    this.text,
    this.category,
    this.publishedAt,
    this.thumbnail,
    this.coverImage,
    this.images,
    this.tags,
    this.imageCount,
    this.likeCount,
    this.commentCount,
    this.likedByCurrentUser
  });

  PostFeedModel.fromJson(Map<String, dynamic> json) {
    // O backend passou a enviar `id` como número (ex.: 1472); aceitamos
    // número ou o formato antigo "<tipo>_<id>" sem quebrar o parse do feed.
    id = json['id']?.toString();
    type = json['type']?.toString();
    title = json['title'];
    text = json['text'];
    category = json['category'];
    publishedAt = json['publishedAt'];
    thumbnail = json['thumbnail'];
    coverImage = json['coverImage'];
    images = json['images'];
    tags = (json['tags'] as List?)?.map((e) => '$e').toList();
    imageCount = json['imageCount'];
    likeCount = json['likeCount'];
    commentCount = json['commentCount'];
    likedByCurrentUser  = json['likedByCurrentUser'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type'] = type;
    data['title'] = title;
    data['text'] = text;
    data['category'] = category;
    data['publishedAt'] = publishedAt;
    data['thumbnail'] = thumbnail;
    data['coverImage'] = coverImage;
    data['images'] = images;
    data['tags'] = tags;
    data['imageCount'] = imageCount;
    data['likeCount'] = likeCount;
    data['commentCount'] = commentCount;
    data['likedByCurrentUser'] =  likedByCurrentUser;
    return data;
  }
}
