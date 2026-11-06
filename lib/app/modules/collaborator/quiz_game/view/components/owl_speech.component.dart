import 'dart:typed_data';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:lottie/lottie.dart';

import 'quiz_colors.dart';

const String owlAsset = 'assets/animations/medical_anim.lottie';
Future<LottieComposition>? _owlComposition;

Future<LottieComposition> loadDotLottie(String asset) async {
  final data = await rootBundle.load(asset);
  final archive = ZipDecoder().decodeBytes(data.buffer.asUint8List());
  final animation = archive.files.firstWhere(
    (f) => f.name.startsWith('animations/') && f.name.endsWith('.json'),
  );
  return MemoryLottie(
    Uint8List.fromList(animation.content as List<int>),
    imageProviderFactory: (image) {
      final file = archive.findFile('images/${image.fileName}');
      return file == null
          ? null
          : MemoryImage(Uint8List.fromList(file.content as List<int>));
    },
  ).load();
}

class OwlComponent extends StatelessWidget {
  final double size;

  const OwlComponent({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        child: FutureBuilder<LottieComposition>(
          future: _owlComposition ??= loadDotLottie(owlAsset),
          builder: (context, snapshot) {
            final composition = snapshot.data;
            if (composition == null) return const SizedBox.shrink();
            return Lottie(composition: composition, width: 80);
          },
        ),
      ),
    );
  }
}

class OwlSpeechComponent extends StatelessWidget {
  final String text;
  final double owlSize;
  final bool typewriter;
  final double fontSize;

  const OwlSpeechComponent({
    super.key,
    required this.text,
    this.owlSize = 110,
    this.typewriter = true,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: fontSize,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: QuizColors.text,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (owlSize > 0) OwlComponent(size: owlSize),
        Expanded(
          child: CustomPaint(
            painter: _BubblePainter(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 14, 14, 14),
              child: Semantics(
                label: text,
                child: ExcludeSemantics(
                  child: typewriter
                      ? AnimatedTextKit(
                          key: ValueKey(text),
                          isRepeatingAnimation: false,
                          displayFullTextOnTap: true,
                          animatedTexts: [
                            TypewriterAnimatedText(
                              text,
                              textStyle: style,
                              cursor: '',
                              speed: const Duration(milliseconds: 22),
                            ),
                          ],
                        )
                      : Text(text, style: style),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BubblePainter extends CustomPainter {
  static const double _tail = 12;
  static const double _radius = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromLTRBR(
      _tail,
      0,
      size.width,
      size.height,
      const Radius.circular(_radius),
    );
    final tailY = size.height - 26;
    final path = Path()
      ..addRRect(body)
      ..moveTo(_tail, tailY - 10)
      ..lineTo(0, tailY + 6)
      ..lineTo(_tail, tailY + 10)
      ..close();

    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = QuizColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
