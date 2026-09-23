import 'package:app_colabora_unimedjp/app/config/colors/colors.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/post_feed.model.dart';
import 'package:app_colabora_unimedjp/app/data/models/collaborator/post_multiplicate.model.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/view/widgets/card_collaborator_action.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/view/widgets/card_feed.component.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/view/widgets/stories_row.component.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/text_app.component.dart';
import 'package:app_colabora_unimedjp/app/routers/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controller/feed.controller.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final FeedController controller = Get.find<FeedController>();
  final TextEditingController _searchCtrl = TextEditingController();

  bool _showSearch = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _closeSearch() {
    _searchCtrl.clear();
    controller.clearHashtagSearch();
    setState(() => _showSearch = false);
  }

  void _submitSearch(String value) {
    final term = value.trim();
    if (term.isEmpty) {
      controller.clearHashtagSearch();
      return;
    }
    FocusScope.of(context).unfocus();
    controller.searchByHashtag(term);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextAppComponent(
          value: 'Feed',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColor.pantone348C,
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () {
            setState(() => _showSearch = true);
          },
          icon: Icon(Icons.search_outlined),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.toNamed(RoutesApp.BIBLIOTECA);
            },
            child: TextAppComponent(
              value: 'Acessar biblioteca',
              color: AppColor.pantone1585C,
            ),
          ),
        ],
        bottom: _showSearch
            ? PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: _SearchBar(
                  controller: _searchCtrl,
                  onSubmitted: _submitSearch,
                  onClear: () {
                    _searchCtrl.clear();
                    controller.clearHashtagSearch();
                  },
                  onClose: _closeSearch,
                ),
              )
            : null,
      ),
      body: SafeArea(
        child: _showSearch ? _buildSearchResults() : _buildFeedList(),
      ),
    );
  }

  Widget _buildSearchResults() {
    return ValueListenableBuilder<bool>(
      valueListenable: controller.isSearchingEvent,
      builder: (context, isSearching, _) {
        return ValueListenableBuilder<List<PostFeedModel>>(
          valueListenable: controller.searchResultsEvent,
          builder: (context, results, __) {
            final term = controller.lastHashtag.trim();

            if (term.isEmpty) {
              return _centeredMessage('Digite uma hashtag e toque em buscar.');
            }
            if (isSearching) {
              return Center(
                child: CircularProgressIndicator(color: AppColor.pantone348C),
              );
            }
            if (results.isEmpty) {
              return _centeredMessage('Nenhum resultado para "$term".');
            }

            return RefreshIndicator(
              color: AppColor.pantone348C,
              onRefresh: () => controller.searchByHashtag(term),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final data = results[index];
                  return CardFeedComponent(
                    key: ValueKey('search_${data.type}_${data.id}'),
                    data: data,
                    onToggleLike: controller.toggleLike,
                    onFetchCommentsPage: (post, page) =>
                        controller.fetchCommentsPage(post, page: page),
                    onSubmitComment: controller.submitComment,
                    onDeleteComment: controller.deletePostComment,
                    canDeleteComment: controller.isMyComment,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFeedList() {
    return RefreshIndicator(
      color: AppColor.pantone348C,
      onRefresh: () => controller.loadFeed(page: 0, size: 10),
      child: Column(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: controller.isLoadingEvent,
            builder: (context, isLoading, _) {
              return isLoading == true
                  ? Container()
                  : Padding(
                      padding: EdgeInsetsGeometry.only(left: 16),
                      child: Row(
                        children: [
                          TextAppComponent(
                            value: 'Eventos, dicas e comunicados',
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: AppColor.pantone7722C,
                          ),
                        ],
                      ),
                    );
            },
          ),
          const StoriesRow(),
          Divider(height: 0, color: AppColor.neutral3),
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: controller.isLoadingEvent,
              builder: (context, isLoading, _) {
                return ValueListenableBuilder(
                  valueListenable: controller.listPostsEvent,
                  builder: (context, list, child) {
                    if (isLoading && list.isEmpty) {
                      return _centeredLoading();
                    }

                    if (list.isEmpty) {
                      return _centeredMessage(
                        'Nenhuma notícia para exibir no momento.',
                      );
                    }

                    return NotificationListener<ScrollNotification>(
                      onNotification: (scrollInfo) {
                        if (scrollInfo.metrics.axis == Axis.vertical &&
                            scrollInfo.metrics.pixels >=
                                scrollInfo.metrics.maxScrollExtent - 200) {
                          controller.loadMore();
                        }
                        return false;
                      },
                      child: ValueListenableBuilder<bool>(
                        valueListenable: controller.isLoadingMoreEvent,
                        builder: (context, isLoadingMore, _) {
                          return ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount:
                                1 + list.length + (isLoadingMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return _buildCollaboratorActionsCarousel();
                              }
                              final postIndex = index - 1;
                              if (postIndex >= list.length) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColor.pantone348C,
                                    ),
                                  ),
                                );
                              }
                              PostFeedModel data = list[postIndex];
                              return CardFeedComponent(
                                key: ValueKey('${data.type}_${data.id}'),
                                data: data,
                                onToggleLike: controller.toggleLike,
                                onFetchCommentsPage: (post, page) => controller
                                    .fetchCommentsPage(post, page: page),
                                onSubmitComment: controller.submitComment,
                                onDeleteComment: controller.deletePostComment,
                                canDeleteComment: controller.isMyComment,
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollaboratorActionsCarousel() {
    return ValueListenableBuilder<List<PostMultiplicateModel>>(
      valueListenable: controller.listPostsMultiplicateEvent,
      builder: (context, list, _) {
        if (list.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 285,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final data = list[index];
              return CardCollaboratorAction(
                key: ValueKey('collaborator_action_${data.type}_${data.id}'),
                data: data,
                onPressed: () => _openCollaboratorAction(data),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openCollaboratorAction(PostMultiplicateModel data) async {
    final url = data.url?.trim();
    if (url == null || url.isEmpty) return;
    try {
      await launchUrl(Uri.parse(url));
    } catch (_) {}
  }

  Widget _centeredLoading() {
    return Shimmer(
      duration: const Duration(milliseconds: 1200),
      interval: const Duration(milliseconds: 400),
      color: Colors.white,
      colorOpacity: 0.35,
      direction: const ShimmerDirection.fromLTRB(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: 5,
        itemBuilder: (context, _) => const _FeedCardSkeleton(),
      ),
    );
  }

  Widget _centeredMessage(String value) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextAppComponent(
              value: value,
              fontWeight: FontWeight.w600,
              fontSize: 16,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedCardSkeleton extends StatelessWidget {
  const _FeedCardSkeleton();

  Widget _box({double? width, required double height, double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColor.neutral4,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.neutral4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho: avatar + nome/data
          Row(
            children: [
              _box(width: 44, height: 44, radius: 22),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _box(width: 140, height: 12),
                  const SizedBox(height: 8),
                  _box(width: 90, height: 10),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _box(height: 12),
          const SizedBox(height: 8),
          _box(height: 12),
          const SizedBox(height: 8),
          _box(width: 200, height: 12),
          const SizedBox(height: 16),
          _box(height: 180, radius: 12),
          const SizedBox(height: 16),
          Row(
            children: [
              _box(width: 60, height: 20),
              const SizedBox(width: 16),
              _box(width: 60, height: 20),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onSubmitted,
    required this.onClear,
    required this.onClose,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Buscar por hashtag (ex.: VACINAÇÃO)',
                prefixIcon: const Icon(Icons.tag),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.clear();
                    onClear();
                  },
                ),
                filled: true,
                fillColor: AppColor.neutral4,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => onSubmitted(controller.text),
            icon: Icon(Icons.search, color: AppColor.pantone348C),
            tooltip: 'Buscar',
          ),
          TextButton(
            onPressed: onClose,
            child: TextAppComponent(
              value: 'Fechar',
              color: AppColor.pantone7722C,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
