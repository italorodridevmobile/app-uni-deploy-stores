import '../../../../data/models/collaborator/media.model.dart';
import '../../../../data/models/collaborator/media_category.model.dart';
import '../../../../data/repository/collaborator/library.repository.dart';
import 'story.model.dart';

const _storyType = 'Post';

/// Quantidade de posts buscados por pagina em cada categoria.
const storiesPageSize = 5;

const _excludedStoryCategories = {'videocast', 'videos', 'podcast'};

/// Stories de uma categoria com paginacao sob demanda: a primeira pagina vem
/// no carregamento da home e as seguintes sao buscadas conforme o colaborador
/// avanca no viewer ([loadMore]). Posts mais recentes primeiro.
class StoryCategoryFeed {
  final String key;
  final String category;
  final String label;
  final LibraryRepository _repository;
  final List<Story> _stories;

  int _nextPage;
  bool _hasMore;
  Future<List<Story>>? _pending;

  StoryCategoryFeed._({
    required this.key,
    required this.category,
    required this.label,
    required LibraryRepository repository,
    required List<Story> stories,
    required int nextPage,
    required bool hasMore,
  }) : _repository = repository,
       _stories = stories,
       _nextPage = nextPage,
       _hasMore = hasMore;

  /// Feed ja completo, sem paginacao (ex.: stories injetados no widget).
  factory StoryCategoryFeed.fixed({
    required String key,
    required String label,
    required List<Story> stories,
    LibraryRepository? repository,
  }) {
    return StoryCategoryFeed._(
      key: key,
      category: key,
      label: label,
      repository: repository ?? LibraryRepository(),
      stories: List.of(stories),
      nextPage: 0,
      hasMore: false,
    );
  }

  List<Story> get stories => List.unmodifiable(_stories);

  bool get hasMore => _hasMore;

  Story get cover => _stories.first;

  /// Busca a proxima pagina e devolve so os posts novos (vazio quando acabou
  /// ou deu erro). Chamadas concorrentes reaproveitam a mesma requisicao.
  Future<List<Story>> loadMore() {
    if (!_hasMore) return Future.value(const []);
    return _pending ??= _fetchNextPage().whenComplete(() => _pending = null);
  }

  Future<List<Story>> _fetchNextPage() async {
    final page = await _fetchStoriesPage(
      _repository,
      category: category,
      label: label,
      page: _nextPage,
    );
    if (page == null) return const [];

    final knownIds = _stories.map((s) => s.id).toSet();
    final fresh = page.stories.where((s) => !knownIds.contains(s.id)).toList();
    _stories.addAll(fresh);
    _nextPage++;
    _hasMore = page.hasMore && page.stories.isNotEmpty;
    return fresh;
  }
}

class StoriesLoader {
  final LibraryRepository libraryRepository;

  StoriesLoader({LibraryRepository? libraryRepository})
    : libraryRepository = libraryRepository ?? LibraryRepository();

  /// Primeira pagina de cada categoria de stories, com as categorias que tem
  /// o post mais recente primeiro. Categorias sem posts ficam de fora.
  Future<List<StoryCategoryFeed>> loadHomeFeeds() async {
    try {
      final categories = await _loadStoryCategories();
      if (categories.isEmpty) return const [];

      final feeds = await Future.wait(categories.map(_loadCategoryFeed));
      final nonEmpty = feeds.whereType<StoryCategoryFeed>().toList();
      nonEmpty.sort(
        (a, b) => storyDate(b.cover).compareTo(storyDate(a.cover)),
      );
      return nonEmpty;
    } catch (_) {
      return const [];
    }
  }

  Future<List<MediaCategoryModel>> _loadStoryCategories() async {
    try {
      final res = await libraryRepository.getCategories();
      if (res.statusCode != 200 || res.body is! List) return const [];
      return (res.body as List)
          .map((e) => MediaCategoryModel.fromJson(e))
          .where(
            (c) => (c.type ?? '').trim().toLowerCase() ==
                _storyType.toLowerCase(),
          )
          .where((c) => !_isExcludedStoryCategory(c))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<StoryCategoryFeed?> _loadCategoryFeed(
    MediaCategoryModel category,
  ) async {
    final categoryName = category.category?.trim();
    if (categoryName == null || categoryName.isEmpty) return null;

    final label = category.label?.trim().isNotEmpty == true
        ? category.label!.trim()
        : categoryName;

    final firstPage = await _fetchStoriesPage(
      libraryRepository,
      category: categoryName,
      label: label,
      page: 0,
    );
    if (firstPage == null || firstPage.stories.isEmpty) return null;

    return StoryCategoryFeed._(
      key: categoryName.toLowerCase(),
      category: categoryName,
      label: label,
      repository: libraryRepository,
      stories: List.of(firstPage.stories),
      nextPage: 1,
      hasMore: firstPage.hasMore,
    );
  }
}

class _StoriesPage {
  final List<Story> stories;
  final bool hasMore;

  const _StoriesPage(this.stories, this.hasMore);
}

Future<_StoriesPage?> _fetchStoriesPage(
  LibraryRepository repository, {
  required String category,
  required String label,
  required int page,
}) async {
  try {
    final res = await repository.getStories(
      category: category,
      page: page,
      size: storiesPageSize,
    );
    final body = res.body;
    if (res.statusCode != 200 || body is! Map || body['content'] is! List) {
      return null;
    }
    final stories = (body['content'] as List)
        .map(
          (e) => _storyFromMedia(MediaModel.fromJson(e), categoryLabel: label),
        )
        .toList();
    final number = (body['number'] as num?)?.toInt() ?? page;
    final totalPages = (body['totalPages'] as num?)?.toInt() ?? 0;
    return _StoriesPage(stories, number + 1 < totalPages);
  } catch (_) {
    return null;
  }
}

DateTime storyDate(Story story) =>
    DateTime.tryParse(story.date?.trim() ?? '') ??
    DateTime.fromMillisecondsSinceEpoch(0);

bool _isExcludedStoryCategory(MediaCategoryModel category) {
  return _excludedStoryCategories.contains(_normalize(category.category)) ||
      _excludedStoryCategories.contains(_normalize(category.label));
}

String _normalize(String? value) {
  const withAccents = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const withoutAccents = 'aaaaaeeeeiiiiooooouuuuc';
  var out = (value ?? '').trim().toLowerCase();
  for (var i = 0; i < withAccents.length; i++) {
    out = out.replaceAll(withAccents[i], withoutAccents[i]);
  }
  return out;
}

Story _storyFromMedia(MediaModel media, {required String categoryLabel}) {
  return Story(
    id: media.id,
    title: media.title,
    category: categoryLabel,
    description: media.description,
    type: _inferMediaKind(media),
    bg: media.bg,
    time: null,
    isLive: media.isLive,
    emphasis: media.emphasis,
    url: media.url,
    date: media.date,
  );
}

String _inferMediaKind(MediaModel media) {
  final url = (media.url ?? '').trim().toLowerCase();
  if (url.contains('youtube.com') || url.contains('youtu.be')) return 'video';

  final hasImage =
      (media.bg?.trim().isNotEmpty ?? false) ||
      (media.url?.trim().startsWith('http') ?? false);
  return hasImage ? 'image' : 'text';
}
