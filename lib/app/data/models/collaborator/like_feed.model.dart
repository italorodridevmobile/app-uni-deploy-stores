class LikeModel {
  String? postId;
  bool? liked;
  int? likesCount;

  LikeModel({this.postId, this.liked, this.likesCount});

  LikeModel.fromJson(Map<String, dynamic> json) {
    postId = json['postId'];
    liked = json['liked'];
    likesCount = json['likesCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['postId'] = postId;
    data['liked'] = liked;
    data['likesCount'] = likesCount;
    return data;
  }
}

class SendLikeFeedModel {
  String? postId;
  bool? liked;
  int? likesCount;

  SendLikeFeedModel({this.postId, this.liked, this.likesCount});

  SendLikeFeedModel.fromJson(Map<String, dynamic> json) {
    postId = json['postId'];
    liked = json['liked'];
    likesCount = json['likesCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['postId'] = postId;
    data['liked'] = liked;
    data['likesCount'] = likesCount;
    return data;
  }
}
