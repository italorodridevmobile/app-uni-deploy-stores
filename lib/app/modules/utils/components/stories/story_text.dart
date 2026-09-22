import 'package:flutter/material.dart';

import '../../../../config/colors/colors.dart';
import 'story.model.dart';
import 'story_colors.dart';
import 'story_content.dart';
import 'story_image.dart';

/// Conteúdo de um Story do tipo "text": sem vídeo, a apresentação inteira
/// é construída a partir de [Story.bg] — cor sólida, OU imagem de fundo
/// (URL http(s) ou base64, resolvida pelo mesmo [StoryImage] usado pelos
/// Stories de imagem) — [Story.title], [Story.description],
/// [Story.category] (exibida no cabeçalho do [StoryViewer], não aqui),
/// [Story.date], [Story.isLive] e [Story.emphasis].
///
/// Quando [Story.emphasis] é true e há título, ele ganha um destaque
/// centralizado (like uma "manchete"); nesse caso ele não se repete no
/// rodapé de metadados, só descrição/data/selo AO VIVO.
class StoryText extends StatelessWidget {
  final Story story;
  final VoidCallback? onShowDetails;

  const StoryText({super.key, required this.story, this.onShowDetails});

  @override
  Widget build(BuildContext context) {
    final bg = story.bg?.trim() ?? '';
    final color = parseStoryColor(bg);
    final hasImage = color == null && bg.isNotEmpty;
    final emphasis = story.emphasis ?? false;
    final title = story.title?.trim() ?? '';
    final highlightTitle = emphasis && title.isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasImage)
          StoryImage(source: bg)
        else
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color ?? AppColor.pantone7722C, AppColor.pantone348C],
              ),
            ),
          ),
        if (hasImage) const StoryReadabilityGradient(),
        if (highlightTitle)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 26,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        StoryMetaFooter(
          story: story,
          showTitle: !highlightTitle,
          onShowDetails: onShowDetails,
        ),
      ],
    );
  }
}
