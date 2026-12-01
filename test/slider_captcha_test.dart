import 'dart:math';

import 'package:app_colabora_unimedjp/app/modules/utils/extensions/slider_captcha.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Largura usada nos testes e geometria derivada (igual ao componente).
const double _width = 320;
const double _thumb = 52 - 8;
const double _maxOffset = _width - _thumb - 8; // percurso do botão na trilha

final _thumbFinder = find.byKey(const ValueKey('slider_captcha_thumb'));
final _holeFinder = find.byKey(const ValueKey('slider_captcha_hole'));
final _pieceFinder = find.byKey(const ValueKey('slider_captcha_piece'));

void main() {
  late int verifiedCount;

  Future<void> pump(
    WidgetTester tester, {
    List<Offset> holes = const [Offset(0.6, 0.3)],
  }) async {
    verifiedCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: _width,
                child: SliderCaptcha(
                  onVerified: () => verifiedCount++,
                  debugHoles: holes,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Arrasta o botão até [target] px na trilha, com duração total [ms].
  /// Compensa a folga inicial do reconhecedor de arraste medindo a posição
  /// real do botão depois do primeiro movimento.
  Future<void> dragThumbTo(
    WidgetTester tester,
    double target, {
    int ms = 600,
  }) async {
    final x0 = tester.getTopLeft(_thumbFinder).dx;
    final gesture = await tester.createGesture();
    await gesture.down(
      tester.getCenter(_thumbFinder),
      timeStamp: Duration.zero,
    );
    await gesture.moveBy(
      const Offset(40, 0),
      timeStamp: Duration(milliseconds: ms ~/ 2),
    );
    await tester.pump();
    final moved = tester.getTopLeft(_thumbFinder).dx - x0;
    await gesture.moveBy(
      Offset(target - moved, 0),
      timeStamp: Duration(milliseconds: ms),
    );
    await tester.pump();
    await gesture.up(timeStamp: Duration(milliseconds: ms));
    await tester.pumpAndSettle();
  }

  double holeLeft(WidgetTester tester) => tester.getTopLeft(_holeFinder).dx;
  double pieceLeft(WidgetTester tester) => tester.getTopLeft(_pieceFinder).dx;

  testWidgets('encaixar a peça no buraco, com calma, verifica', (tester) async {
    await pump(tester);
    await dragThumbTo(tester, 0.6 * _maxOffset);

    expect(verifiedCount, 1);
    expect(find.text('Verificado com sucesso'), findsOneWidget);
    expect(pieceLeft(tester), moreOrLessEquals(holeLeft(tester)));
  });

  testWidgets('soltar longe do buraco não verifica e a peça volta', (
    tester,
  ) async {
    await pump(tester);
    final startLeft = pieceLeft(tester);
    await dragThumbTo(tester, 0.25 * _maxOffset);

    expect(verifiedCount, 0);
    expect(find.text('Encaixe a peça no lugar indicado.'), findsOneWidget);
    expect(pieceLeft(tester), moreOrLessEquals(startLeft, epsilon: 1));
  });

  testWidgets('encaixe rápido demais é recusado', (tester) async {
    await pump(tester);
    await dragThumbTo(tester, 0.6 * _maxOffset, ms: 100);

    expect(verifiedCount, 0);
    expect(find.textContaining('Muito rápido'), findsOneWidget);
  });

  testWidgets('três erros seguidos sorteiam um novo desafio', (tester) async {
    await pump(tester, holes: const [Offset(0.6, 0.3), Offset(0.9, 0.7)]);
    final before = tester.getTopLeft(_holeFinder);

    for (var i = 0; i < 3; i++) {
      await dragThumbTo(tester, 0.2 * _maxOffset);
    }

    final after = tester.getTopLeft(_holeFinder);
    expect(after, isNot(equals(before)));
    expect(find.textContaining('Novo desafio'), findsOneWidget);

    // O novo desafio pode ser resolvido.
    await dragThumbTo(tester, 0.9 * _maxOffset);
    expect(verifiedCount, 1);
  });

  group('com onMaxFailures (login)', () {
    late int maxFailuresCount;

    Future<void> pumpWithMax(WidgetTester tester) async {
      verifiedCount = 0;
      maxFailuresCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: _width,
                  child: SliderCaptcha(
                    onVerified: () => verifiedCount++,
                    onMaxFailures: () => maxFailuresCount++,
                    debugHoles: const [Offset(0.6, 0.3), Offset(0.9, 0.7)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('três erros travam o componente e chamam onMaxFailures', (
      tester,
    ) async {
      await pumpWithMax(tester);
      for (var i = 0; i < 3; i++) {
        await dragThumbTo(tester, 0.2 * _maxOffset);
      }

      expect(maxFailuresCount, 1);
      expect(find.text('Valide sua biometria para entrar'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('slider_captcha_refresh')),
        findsNothing,
      );

      // Travado: nem um encaixe certo conta mais.
      await dragThumbTo(tester, 0.6 * _maxOffset);
      expect(verifiedCount, 0);
      expect(maxFailuresCount, 1);
    });

    testWidgets('label conta 3, 2, 1 e então pede a biometria', (tester) async {
      await pumpWithMax(tester);
      expect(find.text('Você tem 3 tentativas'), findsOneWidget);

      await dragThumbTo(tester, 0.2 * _maxOffset);
      expect(find.text('Você tem 2 tentativas'), findsOneWidget);

      await dragThumbTo(tester, 0.2 * _maxOffset);
      expect(find.text('Você tem 1 tentativa'), findsOneWidget);

      // ↻ não devolve tentativas.
      await tester.tap(find.byKey(const ValueKey('slider_captcha_refresh')));
      await tester.pumpAndSettle();
      expect(find.text('Você tem 1 tentativa'), findsOneWidget);

      await dragThumbTo(tester, 0.2 * _maxOffset);
      expect(find.text('Valide sua biometria para entrar'), findsOneWidget);
    });

    testWidgets('lockedLabel personalizado (PIN do celular)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: _width,
                child: SliderCaptcha(
                  onVerified: () {},
                  onMaxFailures: () {},
                  lockedLabel: 'Use o PIN do celular',
                  lockedIcon: Icons.lock_outline_rounded,
                  debugHoles: const [Offset(0.6, 0.3)],
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await dragThumbTo(tester, 0.2 * _maxOffset);
      }
      expect(find.text('Use o PIN do celular'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    });

    testWidgets('label some depois de verificado', (tester) async {
      await pumpWithMax(tester);
      await dragThumbTo(tester, 0.6 * _maxOffset);
      expect(verifiedCount, 1);
      expect(
        find.byKey(const ValueKey('slider_captcha_attempts')),
        findsNothing,
      );
    });

    testWidgets('o botão ↻ não zera as tentativas', (tester) async {
      await pumpWithMax(tester);
      await dragThumbTo(tester, 0.2 * _maxOffset);
      await dragThumbTo(tester, 0.2 * _maxOffset);

      await tester.tap(find.byKey(const ValueKey('slider_captcha_refresh')));
      await tester.pumpAndSettle();

      // Novo buraco em 0.9: soltar em 0.2 é o terceiro erro.
      await dragThumbTo(tester, 0.2 * _maxOffset);
      expect(maxFailuresCount, 1);
    });

    testWidgets('"muito rápido" não conta como tentativa', (tester) async {
      await pumpWithMax(tester);
      for (var i = 0; i < 3; i++) {
        await dragThumbTo(tester, 0.6 * _maxOffset, ms: 100);
      }
      expect(maxFailuresCount, 0);
    });
  });

  testWidgets('botão de atualizar gera outro desafio', (tester) async {
    await pump(tester, holes: const [Offset(0.6, 0.3), Offset(0.9, 0.7)]);
    final before = tester.getTopLeft(_holeFinder);

    await tester.tap(find.byKey(const ValueKey('slider_captcha_refresh')));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(_holeFinder), isNot(equals(before)));
  });

  testWidgets('depois de verificado ignora novos arrastes', (tester) async {
    await pump(tester);
    await dragThumbTo(tester, 0.6 * _maxOffset);
    final left = pieceLeft(tester);

    await tester.timedDrag(
      _thumbFinder,
      const Offset(-200, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();

    expect(verifiedCount, 1);
    expect(pieceLeft(tester), left);
    expect(find.byKey(const ValueKey('slider_captcha_refresh')), findsNothing);
  });

  testWidgets('mostra o cabeçalho "Etapa de segurança"', (tester) async {
    await pump(tester);
    expect(find.text('Etapa de segurança'), findsOneWidget);
    expect(
      find.text('Resolva o quebra-cabeça encaixando a peça.'),
      findsOneWidget,
    );
  });

  group('aleatoriedade do recorte', () {
    setUp(SliderCaptcha.debugResetHistory);

    Future<void> pumpRandom(WidgetTester tester, {Key? key, int seed = 42}) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: _width,
                  child: SliderCaptcha(
                    key: key,
                    onVerified: () {},
                    random: Random(seed),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    bool farEnough(Offset a, Offset b) =>
        (a.dx - b.dx).abs() >= SliderCaptcha.minDistanceX ||
        (a.dy - b.dy).abs() >= SliderCaptcha.minDistanceY;

    testWidgets('200 desafios seguidos nunca repetem o lugar do anterior', (
      tester,
    ) async {
      await pumpRandom(tester);
      var previous = SliderCaptcha.debugLastHole!;
      final variants = <int>{SliderCaptcha.debugLastVariant!};

      for (var i = 0; i < 200; i++) {
        await tester.tap(find.byKey(const ValueKey('slider_captcha_refresh')));
        await tester.pump();
        final current = SliderCaptcha.debugLastHole!;
        expect(
          farEnough(current, previous),
          isTrue,
          reason: 'desafio $i: $current muito perto de $previous',
        );
        // Dentro da faixa sorteável.
        expect(current.dx, inInclusiveRange(0.45, 0.95));
        expect(current.dy, inInclusiveRange(0.1, 0.9));
        variants.add(SliderCaptcha.debugLastVariant!);
        previous = current;
      }

      // Os 4 formatos de peça aparecem ao longo dos sorteios.
      expect(variants, {0, 1, 2, 3});
    });

    testWidgets('recriar o componente (senha errada) também muda o lugar', (
      tester,
    ) async {
      // Mesma semente nas duas instâncias: sem o histórico estático, o
      // segundo sorteio repetiria exatamente o primeiro.
      await pumpRandom(tester, key: const ValueKey(1), seed: 7);
      final first = SliderCaptcha.debugLastHole!;

      await pumpRandom(tester, key: const ValueKey(2), seed: 7);
      final second = SliderCaptcha.debugLastHole!;

      expect(farEnough(second, first), isTrue);
    });
  });

  testWidgets('leitor de tela confirma com um toque', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    tester.semantics.tap(
      find.semantics.byLabel('Verificação: arraste para encaixar a peça'),
    );
    await tester.pumpAndSettle();

    expect(verifiedCount, 1);
    handle.dispose();
  });
}
