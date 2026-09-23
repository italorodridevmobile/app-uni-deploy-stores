import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/comment_feed.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/pagination.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/post_feed.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/post_multiplicate.model.dart';
import 'package:app_colabora_unimedjp/app/data/repository/collaborator/feed_repository.dart';
import 'package:app_colabora_unimedjp/app/data/utils/statuscode_validator.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:app_colabora_unimedjp/app/services/authentication.service.dart';
import 'package:app_colabora_unimedjp/app/services/profile.service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

typedef LikeToggleResult = ({bool ok, bool liked, int likeCount});
typedef CommentsPage = ({
  List<CommentPostModel> items,
  bool isLast,
  int total,
  int page,
});

class FeedController extends GetxController {
  FeedRepository repo = FeedRepository();
  List<PostFeedModel> posts = [];
  ValueNotifier<List<PostFeedModel>> listPostsEvent = ValueNotifier([]);
  ValueNotifier<List<PostMultiplicateModel>> listPostsMultiplicateEvent =
      ValueNotifier([]);
  ValueNotifier<PaginationModel> pagination = ValueNotifier(PaginationModel());
  ValueNotifier<bool> isLoadingEvent = ValueNotifier(false);
  ValueNotifier<bool> isLoadingMoreEvent = ValueNotifier(false);
  ValueNotifier<PaginationModel?> paginationPosts =
      ValueNotifier<PaginationModel>(PaginationModel());
  ValueNotifier<PaginationModel?> paginationPostsMultiplicate =
      ValueNotifier<PaginationModel>(PaginationModel());
  ValueNotifier<List<PostFeedModel>> searchResultsEvent = ValueNotifier([]);
  ValueNotifier<bool> isSearchingEvent = ValueNotifier(false);
  ValueNotifier<bool> isLoadingActionsEvent = ValueNotifier(false);

  String _lastHashtag = '';
  static const int commentsPageSize = 10;
  String get lastHashtag => _lastHashtag;

  static const int _pageSize = 10;
  int _currentPage = 0;
  bool _isLast = false;

  @override
  void onInit() {
    super.onInit();
    loadFeed(page: 0, size: _pageSize);
    loadPostsMultiplicate(page: 0, size: _pageSize);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isBirthdayToday()) buildModalBirthday();
    });
  }

  bool _isBirthdayToday() {
    if (!Get.isRegistered<ProfileService>()) return false;
    final raw = Get.find<ProfileService>().dataProfile.value?.dataNascimento
        ?.trim();
    if (raw == null || raw.isEmpty) return false;

    final birthDate = DateTime.tryParse(raw);
    if (birthDate == null) return false;

    final today = DateTime.now();
    return birthDate.day == today.day && birthDate.month == today.month;
  }

  Future<void> loadFeed({required int page, required int size}) async {
    final bool isFirstPage = page == 0;

    if (isLoadingEvent.value || isLoadingMoreEvent.value) return;

    if (isFirstPage) {
      isLoadingEvent.value = true;
    } else {
      isLoadingMoreEvent.value = true;
    }

    try {
      final Response res = await repo.getFeed(
        page: page,
        size: size,
        skipLoading: !isFirstPage,
      );

      await AuthStatusCode.getStatus(
        res,
        (success) {
          if (res.body != null && res.body['content'] != null) {
            paginationPosts.value = PaginationModel.fromJson(res.body);
            _isLast = paginationPosts.value?.last ?? true;
            _currentPage = page;

            final novos = (res.body['content'] as List)
                .map((i) => PostFeedModel.fromJson(i))
                .toList();

            if (isFirstPage) {
              listPostsEvent.value = novos;
            } else {
              final atuais = List<PostFeedModel>.from(listPostsEvent.value);
              final existentes = atuais.map((p) => '${p.type}_${p.id}').toSet();
              atuais.addAll(
                novos.where((p) => !existentes.contains('${p.type}_${p.id}')),
              );
              listPostsEvent.value = atuais;
            }
          }
        },
        (error) {
          print(error);
        },
      );
    } finally {
      isLoadingEvent.value = false;
      isLoadingMoreEvent.value = false;
    }
  }

  /// Carrossel genérico de ações do colaborador (todas as
  /// categorias/tipos), exibido logo acima da lista de posts do feed.
  Future<void> loadPostsMultiplicate({
    required int page,
    required int size,
  }) async {
    if (isLoadingActionsEvent.value) return;
    isLoadingActionsEvent.value = true;

    try {
      final Response res = await repo.getPostsMultiplicate(
        page: page,
        size: size,
        skipLoading: true,
      );

      await AuthStatusCode.getStatus(res, (success) {
        if (res.body != null && res.body['content'] != null) {
          paginationPostsMultiplicate.value = PaginationModel.fromJson(
            res.body,
          );
          listPostsMultiplicateEvent.value = (res.body['content'] as List)
              .map((i) => PostMultiplicateModel.fromJson(i))
              .toList();
        }
      }, (error) => print(error));
    } finally {
      isLoadingActionsEvent.value = false;
    }
  }

  Future<void> loadMore() async {
    if (_isLast || isLoadingEvent.value || isLoadingMoreEvent.value) return;
    await loadFeed(page: _currentPage + 1, size: _pageSize);
  }

  Future<void> searchByHashtag(String hashtag) async {
    final term = hashtag.trim();
    _lastHashtag = term;

    final needle = _normalizeTag(term);
    if (needle.isEmpty) {
      searchResultsEvent.value = [];
      return;
    }

    isSearchingEvent.value = true;
    try {
      List<PostFeedModel> remote = <PostFeedModel>[];
      try {
        final Response res = await repo.searchByHashtag(
          hashtag: term,
          skipLoading: true,
        );
        remote = _extractPosts(res.body);
      } catch (e) {
        print('searchByHashtag (API) falhou: $e');
      }

      final local = listPostsEvent.value.where((p) => _matchesTag(p, needle));

      final byKey = <String, PostFeedModel>{};
      for (final p in [...remote, ...local]) {
        byKey['${p.type}_${p.id}'] = p;
      }
      searchResultsEvent.value = byKey.values.toList();
    } catch (e) {
      print('searchByHashtag falhou: $e');
      searchResultsEvent.value = <PostFeedModel>[];
    } finally {
      isSearchingEvent.value = false;
    }
  }

  List<PostFeedModel> _extractPosts(dynamic body) {
    dynamic raw = body;
    if (body is Map) {
      raw = body['content'] ?? body['data'] ?? body['results'] ?? body['items'];
    }
    if (raw is! List) return <PostFeedModel>[];
    return raw
        .whereType<Map>()
        .map((e) => PostFeedModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  String _normalizeTag(String value) {
    const withAccents = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const withoutAccents = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
    var out = value.replaceAll('#', '').trim().toUpperCase();
    for (var i = 0; i < withAccents.length; i++) {
      out = out.replaceAll(withAccents[i], withoutAccents[i].toUpperCase());
    }
    return out.replaceAll(RegExp(r'\s+'), '');
  }

  bool _matchesTag(PostFeedModel post, String needle) {
    final tags = post.tags ?? const <String>[];
    for (final t in tags) {
      if (_normalizeTag('$t').contains(needle)) return true;
    }
    return _normalizeTag(post.title ?? '').contains(needle);
  }

  void clearHashtagSearch() {
    _lastHashtag = '';
    searchResultsEvent.value = [];
  }

  String? _routePostId(PostFeedModel post) {
    final raw = post.id?.trim() ?? '';
    if (raw.isEmpty) return null;
    if (raw.contains('_')) return raw; // já veio como "<tipo>_<id>"
    final slug = (post.type ?? '').trim().toLowerCase();
    return slug.isEmpty ? raw : '${slug}_$raw';
  }

  Future<LikeToggleResult> toggleLike(PostFeedModel post, bool liked) async {
    final routeId = _routePostId(post);
    final fallback = (
      ok: false,
      liked: post.likedByCurrentUser ?? !liked,
      likeCount: post.likeCount ?? 0,
    );
    if (routeId == null) return fallback;

    final Response res = liked
        ? await repo.sendLike(postId: routeId)
        : await repo.deleteLike(postId: routeId);

    LikeToggleResult result = fallback;
    await AuthStatusCode.getStatus(res, (_) {
      final body = res.body;
      final serverLiked = body is Map && body['liked'] is bool
          ? body['liked'] as bool
          : liked;
      final serverCount = body is Map && body['likesCount'] != null
          ? int.tryParse('${body['likesCount']}') ?? (post.likeCount ?? 0)
          : ((post.likeCount ?? 0) + (liked ? 1 : -1)).clamp(0, 1 << 30);
      result = (ok: true, liked: serverLiked, likeCount: serverCount);
      post.likedByCurrentUser = serverLiked;
      post.likeCount = serverCount;
    }, (e) => print(e));

    return result;
  }

  Future<CommentsPage> fetchCommentsPage(
    PostFeedModel post, {
    int page = 0,
    int size = commentsPageSize,
    String? status,
  }) async {
    const CommentsPage empty = (
      items: <CommentPostModel>[],
      isLast: true,
      total: 0,
      page: 0,
    );

    final routeId = _routePostId(post);
    if (routeId == null) return empty;

    try {
      final Response res = await repo.getComments(
        postId: routeId,
        status: status,
        page: page,
        size: size,
      );

      CommentsPage result = empty;
      await AuthStatusCode.getStatus(res, (_) {
        final body = res.body;
        final raw = body is List
            ? body
            : (body is Map ? body['content'] : null);

        final items = <CommentPostModel>[];
        if (raw is List) {
          for (final e in raw) {
            if (e is Map) {
              try {
                items.add(
                  CommentPostModel.fromJson(Map<String, dynamic>.from(e)),
                );
              } catch (err) {
                print('comentário ignorado (parse): $err');
              }
            }
          }
        }

        final map = body is Map ? body : const <String, dynamic>{};
        final number = _asInt(map['number']) ?? page;
        final totalPages = _asInt(map['totalPages']);
        final total = _asInt(map['totalElements']) ?? items.length;
        final isLast = map['last'] is bool
            ? map['last'] as bool
            : (totalPages != null
                  ? number + 1 >= totalPages
                  : items.length < size);

        result = (items: items, isLast: isLast, total: total, page: number);
      }, (e) => print(e));

      return result;
    } catch (e) {
      print('fetchCommentsPage falhou: $e');
      return empty;
    }
  }

  static int? _asInt(dynamic v) => v is int ? v : int.tryParse('${v ?? ''}');

  Future<CommentPostModel?> submitComment(
    PostFeedModel post,
    String content,
  ) async {
    final routeId = _routePostId(post);
    if (routeId == null) return null;

    CommentPostModel? created;
    int? statusCode;
    try {
      final Response res = await repo.sendComment(
        postId: routeId,
        content: content,
      );
      statusCode = res.statusCode;

      await AuthStatusCode.getStatus(res, (_) {
        if (res.body is Map) {
          try {
            created = CommentPostModel.fromJson(
              Map<String, dynamic>.from(res.body),
            );
          } catch (err) {
            print('resposta de comentário sem corpo válido: $err');
          }
        }
      }, (e) => print(e));
    } catch (e) {
      print('submitComment falhou: $e');
      return null;
    }

    if (created == null &&
        (statusCode == 200 || statusCode == 201 || statusCode == 204)) {
      created = CommentPostModel(
        postId: routeId,
        content: content,
        status: 'PENDENTE',
        createdAt: DateTime.now().toIso8601String(),
        author: AuthorPostFeedModel(name: _currentUserName),
      );
    }
    return created;
  }

  Future<bool> deletePostComment(
    PostFeedModel post,
    CommentPostModel comment,
  ) async {
    final routeId = _routePostId(post);
    final commentId = comment.id;
    if (routeId == null || commentId == null) return false;

    final Response res = await repo.deleteComment(
      postId: routeId,
      commentId: commentId.toString(),
    );

    bool ok = false;
    await AuthStatusCode.getStatus(res, (_) => ok = true, (e) => print(e));
    return ok;
  }

  String? get _currentUserName => Get.isRegistered<AuthenticationService>()
      ? Get.find<AuthenticationService>().userSession.value?.name
      : null;

  bool isMyComment(CommentPostModel comment) {
    final me = _currentUserName;
    return me != null &&
        me.isNotEmpty &&
        comment.author?.name?.trim() == me.trim();
  }

  buildModalBirthday() {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: 600,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Lottie.asset(
                  'assets/animations/confetti.json',
                  fit: BoxFit.cover,
                  repeat: true,
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🎉', style: TextStyle(fontSize: 50)),
                    const SizedBox(height: 16),
                    TextAppComponent(
                      value: 'Parabéns pelo seu aniversário!',
                      textAlign: TextAlign.center,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColor.pantone348C,
                    ),
                    const SizedBox(height: 12),
                    TextAppComponent(
                      value:
                          'Desejamos muita felicidade, saúde e momentos incríveis! 🥳',
                      textAlign: TextAlign.center,
                      fontSize: 16,
                      color: AppColor.pantone7722C,
                    ),
                  ],
                ),
              ),

              Positioned(
                top: 12,
                right: 12,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
