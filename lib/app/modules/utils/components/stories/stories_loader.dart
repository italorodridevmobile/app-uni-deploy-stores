import '../../../../data/models/collaborator/media.model.dart';
import '../../../../data/models/collaborator/media_category.model.dart';
import '../../../../data/repository/collaborator/library.repository.dart';
import 'story.model.dart';

/// Tipo de mídia que alimenta a fileira de Stories do feed. As categorias
/// não são mais fixas: vêm de `/media/categories`, e só as que têm
/// `type == 'Post'` entram — cada uma delas é então buscada em
/// `/media/all` (via `getMediasCategory`) para trazer os posts.
const _storyType = 'Post';

/// Setores de `type == 'Post'` que NÃO viram Stories (têm tela/fluxo
/// próprios no app, como VideoCast/Vídeos/PodCast) — comparado por
/// `category` e por `label`, normalizado (sem acento, minúsculo), já que o
/// cadastro não garante grafia consistente entre os dois campos.
const _excludedStoryCategories = {'videocast', 'videos', 'podcast'};

/// Busca o conteúdo que alimenta a fileira de Stories do feed: primeiro
/// `LibraryRepository.getCategories()` para descobrir as categorias do tipo
/// `Post`, depois `LibraryRepository.getMediasCategory(...)` para cada uma
/// delas.
///
/// Uma falha aqui (rede, sessão expirada etc.) nunca vira um erro visível
/// para o usuário — a fileira é conteúdo complementar do feed, então some
/// silenciosamente em vez de atrapalhar o resto da tela.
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

    // O rótulo do setor (ex.: "Eventos mentalmed") vem do cadastro de
    // categorias, não do item de mídia em si — o cadastro pode ter mais de
    // um `category` (slug) apontando pro mesmo `label`, e é por esse label
    // que a fileira de Stories agrupa os avatares.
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
    // Para `type == 'Post'` o admin reaproveita esse campo pra "Data da
    // postagem" (um datepicker), não pra duração — só pra outros tipos de
    // mídia (Vídeo/Música) ele guarda "Duração (minutos)". Se um item
    // trocou de tipo em algum momento e ficou com um número solto aqui
    // (ex.: "180"), `Story.displayDuration` interpretaria como segundos e
    // prenderia esse Story por minutos. Como toda mídia buscada aqui é
    // `type=Post`, esse valor nunca é uma duração de verdade — ignorado de
    // propósito, sempre cai no fallback (`StoryViewer.defaultDuration`).
    time: null,
    isLive: media.isLive,
    emphasis: media.emphasis,
    url: media.url,
    date: media.date,
  );
}

/// [MediaModel.type] traz o tipo de negócio do item (`Post`, sempre igual
/// ao `type` da busca), não o `image`/`video`/`text` que o [StoryViewer]
/// entende — por isso a conversão aqui, baseada no conteúdo do item: link
/// do YouTube em `url` vira vídeo; `bg`/`url` com imagem vira imagem;
/// sem nenhum dos dois vira texto.
String _inferMediaKind(MediaModel media) {
  final url = (media.url ?? '').trim().toLowerCase();
  if (url.contains('youtube.com') || url.contains('youtu.be')) return 'video';

  final hasImage =
      (media.bg?.trim().isNotEmpty ?? false) ||
      (media.url?.trim().startsWith('http') ?? false);
  return hasImage ? 'image' : 'text';
}
