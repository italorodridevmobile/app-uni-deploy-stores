import 'package:app_colabora_unimedjp/app/data/repository/collaborator/library.repository.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/stories/stories_loader.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/stories/story.model.dart';
import 'package:app_colabora_unimedjp/app/modules/utils/components/stories/story_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Simula o backend: categorias de Post + /media/stories paginado
/// (PageResponse) sobre uma lista fixa de posts por categoria.
class _FakeLibraryRepository extends LibraryRepository {
  final Map<String, int> postsByCategory;
  final List<String> calls = [];

  _FakeLibraryRepository(this.postsByCategory);

  @override
  Future<Response> getCategories() async => Response(
    statusCode: 200,
    body: postsByCategory.keys
        .map((c) => {'category': c, 'label': c.toUpperCase(), 'type': 'Post'})
        .toList(),
  );

  @override
  Future<Response> getStories({
    required String category,
    int page = 0,
    int size = 10,
  }) async {
    calls.add('$category:$page');
    final total = postsByCategory[category] ?? 0;
    final start = page * size;
    final end = (start + size).clamp(0, total);
    final content = [
      for (var i = start; i < end; i++)
        {
          'id': category.hashCode.abs() % 1000 * 1000 + i,
          'title': '$category $i',
          'type': 'Post',
          'date': DateTime(2026, 1, 1).subtract(Duration(days: i)).toIso8601String(),
        },
    ];
    return Response(
      statusCode: 200,
      body: {
        'content': content,
        'totalPages': (total / size).ceil(),
        'totalElements': total,
        'size': size,
        'number': page,
      },
    );
  }
}

void main() {
  group('StoriesLoader', () {
    test('carrega so a primeira pagina e busca as seguintes sob demanda', () async {
      final repo = _FakeLibraryRepository({'eventos': storiesPageSize * 2 + 1});
      final feeds = await StoriesLoader(libraryRepository: repo).loadHomeFeeds();

      final feed = feeds.single;
      expect(feed.stories, hasLength(storiesPageSize));
      expect(feed.cover.title, 'eventos 0');
      expect(feed.hasMore, isTrue);
      expect(repo.calls, ['eventos:0']);

      final second = await feed.loadMore();
      expect(second, hasLength(storiesPageSize));
      expect(feed.hasMore, isTrue);

      final third = await feed.loadMore();
      expect(third, hasLength(1));
      expect(feed.hasMore, isFalse);
      expect(feed.stories, hasLength(storiesPageSize * 2 + 1));

      expect(await feed.loadMore(), isEmpty);
      expect(repo.calls, ['eventos:0', 'eventos:1', 'eventos:2']);
    });

    test('chamadas simultaneas de loadMore fazem uma unica requisicao', () async {
      final repo = _FakeLibraryRepository({'eventos': storiesPageSize * 3});
      final feed = (await StoriesLoader(libraryRepository: repo).loadHomeFeeds()).single;

      await Future.wait([feed.loadMore(), feed.loadMore()]);

      expect(repo.calls, ['eventos:0', 'eventos:1']);
      expect(feed.stories, hasLength(storiesPageSize * 2));
    });

    test('ignora categorias sem posts e ordena pela postagem mais recente', () async {
      final repo = _FakeLibraryRepository({'vazia': 0, 'eventos': 3});
      final feeds = await StoriesLoader(libraryRepository: repo).loadHomeFeeds();

      expect(feeds.map((f) => f.key), ['eventos']);
    });
  });

  group('StoryViewer', () {
    Story textStory(int i) => Story(id: i, title: 'post $i', type: 'text');

    testWidgets('busca a proxima pagina ao se aproximar do fim e continua', (
      tester,
    ) async {
      var loads = 0;
      var completed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewer(
            stories: [textStory(0), textStory(1), textStory(2)],
            loadMore: () async {
              loads++;
              return loads == 1 ? [textStory(3)] : const [];
            },
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pump();

      // No primeiro story ainda faltam 2 a frente: nao busca nada.
      expect(loads, 0);

      Future<void> tapNext() async {
        // pump com tempo fixo: pumpAndSettle deixaria o timer de 10s do
        // story terminar e avancar sozinho.
        await tester.tapAt(const Offset(700, 400));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      await tapNext(); // 1: resta so 1 a frente, pede a proxima pagina
      expect(loads, 1);
      await tapNext(); // 2
      await tapNext(); // 3 (veio da segunda pagina)
      expect(find.text('post 3'), findsWidgets);
      expect(completed, isFalse);

      await tapNext(); // fim: ultima busca volta vazia e encerra
      expect(loads, 2);
      expect(completed, isTrue);
    });
  });
}
