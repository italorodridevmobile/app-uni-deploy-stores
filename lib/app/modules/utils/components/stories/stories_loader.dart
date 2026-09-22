import '../../../../data/models/collaborator/media.model.dart';
import '../../../../data/repository/collaborator/library.repository.dart';
import 'story.model.dart';

/// Valor aceito pelo `type` do endpoint `/media/all` para Stories (o
/// mesmo de `TypeLibraryEnum.story`, repetido aqui para não acoplar este
/// componente genérico de Stories ao módulo de biblioteca).
const _storyMediaType = 'Story';

/// Busca o conteúdo que alimenta a fileira de Stories do feed:
/// `LibraryRepository.getAllMedias(type: 'Story')`.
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
      final res = await libraryRepository.getAllMedias(type: _storyMediaType);
      if (res.statusCode != 200 || res.body is! List) return const [];
      return (res.body as List)
          .map((e) => _storyFromMedia(MediaModel.fromJson(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

Story _storyFromMedia(MediaModel media) {
  return Story(
    id: media.id,
    title: media.title,
    category: media.category,
    description: media.description,
    type: _inferMediaKind(media),
    bg: media.bg,
    time: media.time,
    isLive: media.isLive,
    emphasis: media.emphasis,
    url: media.url,
    date: media.date,
  );
}

/// [MediaModel.type] traz o tipo de origem (`Story`, sempre igual ao
/// `type` da busca), não o `image`/`video`/`text` que o [StoryViewer]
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
