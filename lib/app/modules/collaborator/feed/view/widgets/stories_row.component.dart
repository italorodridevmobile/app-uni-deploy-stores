import 'package:flutter/material.dart';

import '../../../../../config/colors/colors.dart';
import '../../../../utils/components/stories/stories_loader.dart';
import '../../../../utils/components/stories/story.model.dart';
import '../../../../utils/components/stories/story_image.dart';
import '../../../../utils/components/stories/story_viewer.dart';

/// Fileira de Stories no topo do feed, no estilo Instagram: um círculo por
/// Story, com anel colorido (destaque para `emphasis`/`isLive`) e abre o
/// [StoryViewer] em tela cheia ao tocar.
///
/// Sem [stories] explícito, busca sozinha via [StoriesLoader]
/// (`/media/all?type=Story`) assim que é montada. Passar [stories] pula
/// essa busca — útil para testes ou para quem já tem os dados prontos.
class StoriesRow extends StatefulWidget {
  final List<Story>? stories;

  const StoriesRow({super.key, this.stories});

  @override
  State<StoriesRow> createState() => _StoriesRowState();
}

class _StoriesRowState extends State<StoriesRow> {
  final StoriesLoader _loader = StoriesLoader();
  List<Story> _stories = const [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.stories != null) {
      _stories = widget.stories!;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final stories = await _loader.loadHomeStories();
    if (!mounted) return;
    setState(() {
      _stories = stories;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const _StoriesRowSkeleton();
    if (_stories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 104,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemCount: _stories.length,
        itemBuilder: (context, index) {
          final story = _stories[index];
          return _StoryAvatar(
            key: ValueKey('story_${story.id ?? index}'),
            story: story,
            onTap: () => _openViewer(context, index),
          );
        },
      ),
    );
  }

  void _openViewer(BuildContext context, int index) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (context, animation, secondaryAnimation) {
          return StoryViewer(
            stories: _stories,
            initialIndex: index,
            onClose: () => Navigator.of(context).pop(),
            onComplete: () => Navigator.of(context).pop(),
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}

class _StoriesRowSkeleton extends StatelessWidget {
  const _StoriesRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.neutral4,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 40,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColor.neutral4,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StoryAvatar extends StatelessWidget {
  final Story story;
  final VoidCallback onTap;

  const _StoryAvatar({super.key, required this.story, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isLive = story.isLive ?? false;
    final emphasis = story.emphasis ?? false;
    final ringColors = isLive
        ? const [Color(0xFFE53935), Color(0xFFFF8A65)]
        : emphasis
            ? const [AppColor.pantone1585C, AppColor.pantone382C]
            : const [AppColor.pantone348C, AppColor.pantone7722C];

    final imageSource = story.bg?.trim().isNotEmpty == true
        ? story.bg
        : story.url;
    final label = story.category?.trim().isNotEmpty == true
        ? story.category!.trim()
        : (story.title?.trim() ?? '');

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: ringColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: ClipOval(child: StoryImage(source: imageSource)),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColor.neutral1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
