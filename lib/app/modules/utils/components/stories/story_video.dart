import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Conteúdo de um Story do tipo "video". Reproduz [url] automaticamente,
/// avisa [onDurationResolved] assim que a duração real do vídeo é
/// conhecida (o [StoryViewer] usa isso para calibrar a barra de
/// progresso) e obedece [paused] para pausar/retomar em sincronia com o
/// "pressionar e segurar" do viewer. Falhas de carregamento caem em
/// [onError], sem derrubar o restante da experiência.
class StoryVideo extends StatefulWidget {
  final String url;
  final bool paused;
  final ValueChanged<Duration> onDurationResolved;
  final VoidCallback onError;

  const StoryVideo({
    super.key,
    required this.url,
    required this.paused,
    required this.onDurationResolved,
    required this.onError,
  });

  @override
  State<StoryVideo> createState() => _StoryVideoState();
}

class _StoryVideoState extends State<StoryVideo> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final uri = widget.url.isEmpty ? null : Uri.tryParse(widget.url);
    if (uri == null) {
      _fail();
      return;
    }

    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;

    try {
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      await controller.setLooping(false);
      setState(() => _initialized = true);
      widget.onDurationResolved(controller.value.duration);
      if (!widget.paused) {
        controller.play();
      }
    } catch (_) {
      _fail();
    }
  }

  void _fail() {
    if (!mounted) return;
    setState(() => _hasError = true);
    widget.onError();
  }

  @override
  void didUpdateWidget(covariant StoryVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    if (controller == null ||
        !_initialized ||
        widget.paused == oldWidget.paused) {
      return;
    }
    if (widget.paused) {
      controller.pause();
    } else {
      controller.play();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: const Icon(
          Icons.videocam_off_outlined,
          color: Colors.white54,
          size: 48,
        ),
      );
    }

    final controller = _controller;
    if (!_initialized || controller == null) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(child: CircularProgressIndicator(color: Colors.white70)),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}
