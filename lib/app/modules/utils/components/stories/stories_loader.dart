import '../../../../data/models/collaborator/media.model.dart';
import '../../../../data/models/collaborator/media_category.model.dart';
import '../../../../data/repository/collaborator/library.repository.dart';
import 'story.model.dart';

const _storyType = 'Post';

const _excludedStoryCategories = {'videocast', 'videos', 'podcast'};

class StoriesLoader {
  final LibraryRepository libraryRepository;

  StoriesLoader({LibraryRepository? libraryRepository})
    : libraryRepository = libraryRepository ?? LibraryRepository();

  Future<List<Story>> loadHomeStories() async {
    try {
      final categories = await _loadStoryCategories();
      if (categories.isEmpty) return const [];

      final byCategory = await Future.wait(
        categories.map(_loadCategoryStories),
      );
      return byCategory.expand((stories) => stories).toList();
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

  Future<List<Story>> _loadCategoryStories(MediaCategoryModel category) async {
    final categoryName = category.category?.trim();
    if (categoryName == null || categoryName.isEmpty) return const [];

    final label = category.label?.trim().isNotEmpty == true
        ? category.label!.trim()
        : categoryName;

    try {
      final res = await libraryRepository.getMediasCategory(
        category: categoryName,
        type: _storyType,
      );
      if (res.statusCode != 200 || res.body is! List) return const [];
      return (res.body as List)
          .map(
            (e) => _storyFromMedia(MediaModel.fromJson(e), categoryLabel: label),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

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
