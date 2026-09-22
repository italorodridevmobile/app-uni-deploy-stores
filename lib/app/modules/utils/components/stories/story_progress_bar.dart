import 'package:flutter/material.dart';

/// Barra de progresso no topo do [StoryViewer]: um segmento por Story,
/// cheio para os já vistos, animado para o atual e vazio para os
/// seguintes. Só o segmento ativo escuta [animation] via [AnimatedBuilder],
/// para não reconstruir os demais a cada frame.
class StoryProgressBar extends StatelessWidget {
  final int itemCount;
  final int currentIndex;
  final Animation<double> animation;

  const StoryProgressBar({
    super.key,
    required this.itemCount,
    required this.currentIndex,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(itemCount, (index) {
        final state = index < currentIndex
            ? _SegmentState.done
            : index == currentIndex
                ? _SegmentState.active
                : _SegmentState.pending;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _StorySegment(state: state, animation: animation),
          ),
        );
      }),
    );
  }
}

enum _SegmentState { done, active, pending }

class _StorySegment extends StatelessWidget {
  final _SegmentState state;
  final Animation<double> animation;

  const _StorySegment({required this.state, required this.animation});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 3,
        color: Colors.white.withOpacity(0.35),
        alignment: Alignment.centerLeft,
        child: switch (state) {
          _SegmentState.active => AnimatedBuilder(
              animation: animation,
              builder: (context, _) => FractionallySizedBox(
                widthFactor: animation.value.clamp(0.0, 1.0),
                child: Container(color: Colors.white),
              ),
            ),
          _SegmentState.done => Container(color: Colors.white),
          _SegmentState.pending => const SizedBox.shrink(),
        },
      ),
    );
  }
}
