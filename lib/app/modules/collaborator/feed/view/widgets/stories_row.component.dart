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
  List<Story> _stories = const [];
  Set<String> _viewedIds = const {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.stories != null) {
      _stories = widget.stories!;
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
      _stories = widget.stories!;
    }
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final stories = await _loader.loadHomeStories();
    if (!mounted) return;
    setState(() {
      _stories = stories;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const _StoriesRowSkeleton();
    if (_stories.isEmpty) return const SizedBox.shrink();

    final groups = _groupByCategoryMostRecentFirst(_stories);

    return SizedBox(
      height: _rowHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          // O avatar mostra sempre o Story mais recente do setor; ao tocar,
          // abre o viewer com todos os Stories daquele setor.
          final cover = group.value.last;
          return _StoryAvatar(
            key: ValueKey('story_category_${group.key}'),
            story: cover,
            viewed: _viewedIds.contains(group.key),
            onTap: () => _openViewer(context, group.key, group.value),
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

  void _openViewer(
    BuildContext context,
    String categoryKey,
    List<Story> categoryStories,
  ) {
    _markCategoryViewed(categoryKey);
    // `onClose` (toque/gesto de voltar) e `onComplete` (fim automático do
    // último Story) podem disparar no mesmo frame — sem essa trava, os dois
    // chamam Navigator.pop() em sequência e o segundo pop, ainda com o
    // primeiro em andamento, derruba o app com '!_debugLocked'.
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
            stories: categoryStories,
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

/// Agrupa os Stories por setor (categoria), cada grupo ordenado do mais
/// antigo para o mais novo — é essa ordem que o viewer percorre quando o
/// usuário toca no avatar. Os grupos em si vêm ordenados pelo Story mais
/// recente de cada um, do mais novo pro mais antigo, para decidir a ordem
/// dos avatares na fileira.
List<MapEntry<String, List<Story>>> _groupByCategoryMostRecentFirst(
  List<Story> stories,
) {
  final byCategory = <String, List<Story>>{};
  for (final story in stories) {
    byCategory.putIfAbsent(_categoryKey(story), () => []).add(story);
  }
  for (final group in byCategory.values) {
    group.sort((a, b) => _storyDate(a).compareTo(_storyDate(b)));
  }

  final groups = byCategory.entries.toList();
  groups.sort(
    (a, b) => _storyDate(b.value.last).compareTo(_storyDate(a.value.last)),
  );
  return groups;
}

/// Chave de agrupamento normalizada (trim + lowercase): o cadastro de
/// categorias não garante texto idêntico entre registros do mesmo setor
/// ("Eventos" vs "eventos", espaço sobrando etc.) — sem normalizar isso,
/// cada variação vira um avatar duplicado em vez de cair no mesmo setor.
String _categoryKey(Story story) {
  final category = story.category?.trim().toLowerCase();
  return category?.isNotEmpty == true ? category! : 'story_${story.id}';
}

DateTime _storyDate(Story story) =>
    DateTime.tryParse(story.date?.trim() ?? '') ??
    DateTime.fromMillisecondsSinceEpoch(0);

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
    // Já visto tem prioridade sobre destaque/"ao vivo": vira um anel cinza
    // sólido, como no Instagram.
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
