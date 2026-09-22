import 'package:app_colabora_unimedjp/app/data/provider/api.provider.dart';
import 'package:get/get.dart';

import '../../../modules/utils/extensions/async_extensions.dart';

class FeedRepository {
  ApiProvider api = ApiProvider();

  Future<Response> getPostsMultiplicate({
    required int page,
    required int size,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/collaborator-action/all',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
    );
  }

  Future<Response> getFeed({
    required int page,
    required int size,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/feed',
        query: {'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
    );
  }

  Future<Response> searchByHashtag({
    required String hashtag,
    int page = 0,
    int size = 10,
    bool skipLoading = false,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/feed/search',
        query: {'hashtag': hashtag, 'page': '$page', 'size': '$size'},
        skipLoading: skipLoading,
      ),
    );
  }

  Future<Response> getLike({required String postId}) async {
    return await AsyncExtension.retry(
      () => api.sendGet(router: '/feed/$postId/like', skipLoading: false),
    );
  }

  Future<Response> sendLike({required String postId}) async {
    return await AsyncExtension.retry(
      () => api.sendPost(router: '/feed/$postId/like', skipLoading: false),
    );
  }

  Future<Response> deleteLike({required String postId}) async {
    return await AsyncExtension.retry(
      () => api.sendDelete(router: '/feed/$postId/like', skipLoading: false),
    );
  }

  Future<Response> sendComment({
    required String postId,
    required String content,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendPost(
        router: '/feed/$postId/comments',
        body: {'content': content},
        skipLoading: false,
      ),
    );
  }

  Future<Response> getComments({
    required String postId,
    String? status,
    int page = 0,
    int size = 10,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendGet(
        router: '/feed/$postId/comments',
        query: {
          'page': '$page',
          'size': '$size',
          if (status != null && status.isNotEmpty) 'status': status,
        },
      ),
    );
  }

  Future<Response> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    return await AsyncExtension.retry(
      () => api.sendDelete(router: '/feed/$postId/comments/$commentId'),
    );
  }
}
