import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'story.model.dart';
import 'story_content.dart';
import 'story_details_sheet.dart';
import 'story_progress_bar.dart';

/// Busca os proximos stories (proxima pagina). Lista vazia = nao ha mais.
typedef StoryPageLoader = Future<List<Story>> Function();

class StoryViewer extends StatefulWidget {
  final List<Story> stories;

  /// Quando informado, o viewer pede a proxima pagina conforme o colaborador
  /// se aproxima do ultimo story carregado.
  final StoryPageLoader? loadMore;
  final int initialIndex;
  final Duration defaultDuration;
  final VoidCallback? onComplete;
  final ValueChanged<Story>? onStoryChanged;
  final VoidCallback? onClose;

  const StoryViewer({
    super.key,
    required this.stories,
    this.loadMore,
    this.initialIndex = 0,
    this.defaultDuration = const Duration(seconds: 10),
    this.onComplete,
    this.onStoryChanged,
    this.onClose,
  });

  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer>
    with SingleTickerProviderStateMixin {
  static const _transitionDuration = Duration(milliseconds: 250);

  /// Comeca a buscar a proxima pagina quando faltam ate N stories carregados.
  static const _prefetchThreshold = 2;

  late final PageController _pageController;
  late final AnimationController _progressController;
  late final List<Story> _stories;
  late int _currentIndex;

  bool _isPaused = false;
  bool _videoReady = true;
  bool _completedNotified = false;

  late bool _hasMore;
  Future<void>? _loadingMore;
  bool _waitingForMore = false;

  @override
  void initState() {
    super.initState();
    _stories = List.of(widget.stories);
    _hasMore = widget.loadMore != null;
    _currentIndex = _stories.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, _stories.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
    _progressController = AnimationController(
      vsync: this,
      duration: widget.defaultDuration,
    )..addStatusListener(_handleAnimationStatus);

    if (_stories.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _prepareStory(_currentIndex);
        widget.onStoryChanged?.call(_stories[_currentIndex]);
        _prefetchIfNeeded();
      });
    }
  }

  void _prefetchIfNeeded() {
    if (_currentIndex >= _stories.length - _prefetchThreshold) _fetchMore();
  }

  /// Busca a proxima pagina (uma por vez) e acrescenta ao final da lista.
  Future<void> _fetchMore() {
    final loader = widget.loadMore;
    if (!_hasMore || loader == null) return Future.value();
    return _loadingMore ??= () async {
      try {
        final next = await loader();
        if (!mounted) return;
        setState(() {
          if (next.isEmpty) {
            _hasMore = false;
          } else {
            _stories.addAll(next);
          }
        });
      } catch (_) {
        if (mounted) setState(() => _hasMore = false);
      } finally {
        _loadingMore = null;
      }
    }();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _goToNext();
    }
  }

  void _prepareStory(int index) {
    _progressController.stop();
    _progressController.value = 0;

    final story = _stories[index];
    final type = (story.type ?? '').toLowerCase();

    if (type == 'video') {
      _videoReady = false;
      return;
    }

    _videoReady = true;
    _progressController.duration = story.displayDuration(
      fallback: widget.defaultDuration,
    );
    if (!_isPaused) _progressController.forward();
  }

  void _handlePageChanged(int index) {
    setState(() => _currentIndex = index);
    _completedNotified = false;
    _prepareStory(index);
    widget.onStoryChanged?.call(_stories[index]);
    _prefetchIfNeeded();
  }

  void _onVideoDuration(int index, Duration duration) {
    if (!mounted || index != _currentIndex) return;
    _videoReady = true;
    _progressController.duration =
        duration > Duration.zero ? duration : widget.defaultDuration;
    if (!_isPaused) _progressController.forward(from: 0);
  }

  void _onVideoError(int index) =>
      _onVideoDuration(index, widget.defaultDuration);

  void _pause() {
    if (_isPaused) return;
    setState(() => _isPaused = true);
    if (_videoReady) _progressController.stop();
  }

  void _resume() {
    if (!_isPaused) return;
    setState(() => _isPaused = false);
    if (_videoReady) _progressController.forward();
  }

  Future<void> _showDetails(Story story) async {
    _pause();
    await StoryDetailsSheet.show(context, story: story);
    if (mounted) _resume();
  }

  void _goToNext() {
    if (_waitingForMore) return;
    if (_currentIndex >= _stories.length - 1) {
      if (_hasMore) {
        _waitForNextPage();
        return;
      }
      if (!_completedNotified) {
        _completedNotified = true;
        widget.onComplete?.call();
      }
      return;
    }
    _pageController.animateToPage(
      _currentIndex + 1,
      duration: _transitionDuration,
      curve: Curves.easeOut,
    );
  }

  /// Chegou ao ultimo story carregado antes da proxima pagina responder:
  /// mostra um carregando e segue (ou encerra) quando a busca terminar.
  Future<void> _waitForNextPage() async {
    setState(() => _waitingForMore = true);
    await _fetchMore();
    if (!mounted) return;
    setState(() => _waitingForMore = false);
    _goToNext();
  }

  void _goToPrevious() {
    if (_waitingForMore || _currentIndex == 0) return;
    _pageController.animateToPage(
      _currentIndex - 1,
      duration: _transitionDuration,
      curve: Curves.easeOut,
    );
  }

  void _handleTap(TapUpDetails details) {
    final width = MediaQuery.of(context).size.width;
    if (details.localPosition.dx < width * 0.3) {
      _goToPrevious();
    } else {
      _goToNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_stories.isEmpty) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _CloseButton(onTap: widget.onClose),
              ),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) widget.onClose?.call();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: _handleTap,
                onLongPressStart: (_) => _pause(),
                onLongPressEnd: (_) => _resume(),
                onLongPressCancel: _resume,
                child: PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _stories.length,
                  onPageChanged: _handlePageChanged,
                  itemBuilder: (context, index) {
                    final story = _stories[index];
                    final isCurrent = index == _currentIndex;
                    return StoryContent(
                      story: story,
                      paused: _isPaused || !isCurrent,
                      onVideoDuration: (duration) =>
                          _onVideoDuration(index, duration),
                      onVideoError: () => _onVideoError(index),
                      onShowDetails: () => _showDetails(story),
                    );
                  },
                ),
              ),
              _buildHeader(),
              if (_waitingForMore)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final story = _stories[_currentIndex];
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Column(
            children: [
              StoryProgressBar(
                itemCount: _stories.length,
                currentIndex: _currentIndex,
                animation: _progressController,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      story.category?.trim() ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _CloseButton(onTap: widget.onClose),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _CloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.28),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
      ),
    );
  }
}
