import 'package:flutter/material.dart';

import '../../extensions/date_time_extensions.dart';
import 'story.model.dart';
import 'story_image.dart';
import 'story_video.dart';
import 'story_text.dart';

/// Escolhe, a partir de [Story.type], como o conteúdo do Story em tela
/// cheia é desenhado. `image`/`video` recebem o mesmo tratamento de fundo
/// escuro + gradiente + rodapé de metadados ([StoryMetaFooter]); `text`
/// (ou qualquer tipo desconhecido usado como texto) delega tudo a
/// [StoryText], que já cuida do próprio fundo e rodapé.
class StoryContent extends StatelessWidget {
  final Story story;
  final bool paused;
  final ValueChanged<Duration> onVideoDuration;
  final VoidCallback onVideoError;
  final VoidCallback? onShowDetails;

  const StoryContent({
    super.key,
    required this.story,
    required this.paused,
    required this.onVideoDuration,
    required this.onVideoError,
    this.onShowDetails,
  });

  @override
  Widget build(BuildContext context) {
    final type = (story.type ?? '').toLowerCase();

    if (type == 'text') {
      return StoryText(story: story, onShowDetails: onShowDetails);
    }

    final Widget media = type == 'video'
        ? StoryVideo(
            url: story.url ?? '',
            paused: paused,
            onDurationResolved: onVideoDuration,
            onError: onVideoError,
          )
        : StoryImage(source: _imageSource(story));

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        media,
        const StoryReadabilityGradient(),
        StoryMetaFooter(story: story, onShowDetails: onShowDetails),
      ],
    );
  }
}

/// `bg` é a imagem em si quando vem de `MediaModel` (base64, como nos
/// cards de filme/música/post da biblioteca); `url` só serve de imagem
/// para Stories vindos de notícia, onde os dois campos coincidem.
String? _imageSource(Story story) {
  final bg = story.bg?.trim();
  if (bg != null && bg.isNotEmpty) return bg;
  return story.url;
}

/// [Story.date] chega em ISO 8601 (ex.: "2026-09-22T11:06:18-03:00") — aqui
/// vira "dd/MM/yyyy HH:mm", padrão br usado no resto do app (ver
/// `CardCollaboratorAction.getStringDate`). Se não for parseável, mostra o
/// valor cru em vez de sumir com a informação.
String _formatStoryDate(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return '';
  try {
    return DateTimeExtensions.formatDate(value, 'dd/MM/yyyy HH:mm');
  } catch (_) {
    return value;
  }
}

/// Gradiente escuro no topo e na base, para o texto ficar legível sobre
/// qualquer imagem/vídeo de fundo.
class StoryReadabilityGradient extends StatelessWidget {
  const StoryReadabilityGradient({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x99000000),
              Color(0x00000000),
              Color(0x00000000),
              Color(0xCC000000),
            ],
            stops: [0.0, 0.25, 0.55, 1.0],
          ),
        ),
      ),
    );
  }
}

/// Bloco de metadados no rodapé: selo "AO VIVO", título, botão "Ver
/// detalhes" (abre [StoryDetailsSheet] com a descrição completa) e data.
/// Compartilhado por image/video e reaproveitado por [StoryText].
class StoryMetaFooter extends StatelessWidget {
  final Story story;
  final bool showTitle;
  final VoidCallback? onShowDetails;

  const StoryMetaFooter({
    super.key,
    required this.story,
    this.showTitle = true,
    this.onShowDetails,
  });

  @override
  Widget build(BuildContext context) {
    final emphasis = story.emphasis ?? false;
    final isLive = story.isLive ?? false;
    final title = story.title?.trim() ?? '';
    final date = _formatStoryDate(story.date);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLive) ...[
                const _LiveBadge(),
                const SizedBox(height: 8),
              ],
              if (showTitle && title.isNotEmpty)
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: emphasis ? 24 : 19,
                    height: 1.2,
                  ),
                  maxLines: emphasis ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (onShowDetails != null) ...[
                const SizedBox(height: 10),
                _DetailsButton(onTap: onShowDetails!),
              ],
              if (date.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  date,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão "Ver detalhes" que substitui a descrição inline do Story: abre
/// [StoryDetailsSheet] com o conteúdo completo. Um `GestureDetector`
/// próprio (não `InkWell`, pra não depender de um `Material` ancestral
/// sobre um fundo escuro) — por ser a folha mais interna na árvore de
/// gestos, ele "ganha" a arena de toque sobre o `GestureDetector` de tela
/// cheia do [StoryViewer] (que avança/volta Story), então tocar aqui não
/// também navega.
class _DetailsButton extends StatelessWidget {
  final VoidCallback onTap;

  const _DetailsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.4)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline_rounded, color: Colors.white, size: 15),
            SizedBox(width: 6),
            Text(
              'Ver detalhes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveBadge extends StatefulWidget {
  const _LiveBadge();

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE53935),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _controller,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'AO VIVO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
