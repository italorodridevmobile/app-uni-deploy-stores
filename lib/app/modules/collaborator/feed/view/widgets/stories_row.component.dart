import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/stories/stories_loader.dart';
import '../../../../utils/components/stories/story.model.dart';
import '../../../../utils/components/stories/story_image.dart';
import '../../../../utils/components/stories/story_viewed_store.dart';
import '../../../../utils/components/stories/story_viewer.dart';

const double _rowHeight = 112;

class StoriesRow extends StatefulWidget {
  final List<Story>? stories;

  const StoriesRow({super.key, this.stories});

  @override
  State<StoriesRow> createState() => _StoriesRowState();
}

class _StoriesRowState extends State<StoriesRow> {
  final StoriesLoader _loader = StoriesLoader();
  final StoryViewedStore _viewedStore = StoryViewedStore();
  List<StoryCategoryFeed> _feeds = const [];
  Set<String> _viewedIds = const {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.stories != null) {
      _feeds = _fixedFeedsByCategory(widget.stories!);
    } else {
      _load();
    }
    _loadViewed();
  }

  Future<void> _loadViewed() async {
    final viewed = await _viewedStore.loadViewedIds();
    if (!mounted) return;
    setState(() => _viewedIds = viewed);
  }

  @override
  void didUpdateWidget(covariant StoriesRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stories != null && widget.stories != oldWidget.stories) {
      _feeds = _fixedFeedsByCategory(widget.stories!);
    }
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final feeds = await _loader.loadHomeFeeds();
    if (!mounted) return;
    setState(() {
      _feeds = feeds;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const _StoriesRowSkeleton();
    if (_feeds.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: _rowHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemCount: _feeds.length,
        itemBuilder: (context, index) {
          final feed = _feeds[index];
          return _StoryAvatar(
            key: ValueKey('story_category_${feed.key}'),
            story: feed.cover,
            viewed: _viewedIds.contains(feed.key),
            onTap: () => _openViewer(context, feed),
          );
        },
      ),
    );
  }

  void _markCategoryViewed(String categoryKey) {
    if (_viewedIds.contains(categoryKey)) return;
    setState(() => _viewedIds = {..._viewedIds, categoryKey});
    _viewedStore.markViewed(categoryKey);
  }

  void _openViewer(BuildContext context, StoryCategoryFeed feed) {
    _markCategoryViewed(feed.key);
    var closed = false;
    void closeViewer() {
      if (closed) return;
      closed = true;
      Navigator.of(context).pop();
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (context, animation, secondaryAnimation) {
          return StoryViewer(
            stories: feed.stories,
            loadMore: feed.hasMore ? feed.loadMore : null,
            onClose: closeViewer,
            onComplete: closeViewer,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}

/// Agrupa stories injetados no widget em feeds sem paginacao, na mesma ordem
/// do carregamento remoto: posts e categorias mais recentes primeiro.
List<StoryCategoryFeed> _fixedFeedsByCategory(List<Story> stories) {
  final byCategory = <String, List<Story>>{};
  for (final story in stories) {
    byCategory.putIfAbsent(_categoryKey(story), () => []).add(story);
  }
  final feeds = byCategory.entries.map((entry) {
    final sorted = List.of(entry.value)
      ..sort((a, b) => storyDate(b).compareTo(storyDate(a)));
    final label = sorted.first.category?.trim();
    return StoryCategoryFeed.fixed(
      key: entry.key,
      label: label?.isNotEmpty == true ? label! : entry.key,
      stories: sorted,
    );
  }).toList();
  feeds.sort((a, b) => storyDate(b.cover).compareTo(storyDate(a.cover)));
  return feeds;
}

String _categoryKey(Story story) {
  final category = story.category?.trim().toLowerCase();
  return category?.isNotEmpty == true ? category! : 'story_${story.id}';
}

class _StoriesRowSkeleton extends StatelessWidget {
  const _StoriesRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _rowHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.neutral4,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 40,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColor.neutral4,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StoryAvatar extends StatelessWidget {
  final Story story;
  final bool viewed;
  final VoidCallback onTap;

  const _StoryAvatar({
    super.key,
    required this.story,
    required this.onTap,
    this.viewed = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLive = story.isLive ?? false;
    final emphasis = story.emphasis ?? false;
    final ringColors = viewed
        ? const [AppColor.neutral2, AppColor.neutral2]
        : isLive
        ? const [Color(0xFFE53935), Color(0xFFFF8A65)]
        : emphasis
        ? const [AppColor.pantone1585C, AppColor.pantone382C]
        : const [AppColor.pantone348C, AppColor.pantone7722C];

    final imageSource = story.bg?.trim().isNotEmpty == true
        ? story.bg
        : story.url;
    final label = story.category?.trim().isNotEmpty == true
        ? story.category!.trim()
        : (story.title?.trim() ?? '');

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: ringColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: ClipOval(child: StoryImage(source: imageSource)),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 72,
                height: 16,
                child: Text(
                  label.isNotEmpty
                      ? '${label[0].toUpperCase()}${label.substring(1).toLowerCase()}'
                      : label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: AppColor.pantone7722C,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
