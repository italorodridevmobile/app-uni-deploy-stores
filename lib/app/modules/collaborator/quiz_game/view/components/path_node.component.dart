import 'package:flutter/material.dart';
import 'package:rive/rive.dart' show RiveAnimation;

import '../../../../../data/models/collaborator/quiz_game.model.dart';
import '../../../../utils/components/text_app.component.dart';
import 'path_layout.dart';
import 'quiz_colors.dart';

class PathNodeStyle {
  final IconData icon;
  final String? caption;

  const PathNodeStyle(this.icon, this.caption);

  static PathNodeStyle of(QuizPathSectionModel section) {
    switch (section.state) {
      case QuizSectionState.locked:
        return const PathNodeStyle(Icons.lock_rounded, 'Bloqueada');
      case QuizSectionState.available:
        return const PathNodeStyle(Icons.star_rounded, null);
      case QuizSectionState.inProgress:
        return PathNodeStyle(
          Icons.play_arrow_rounded,
          '${section.answeredCount}/${section.totalQuestions} respondidas',
        );
      case QuizSectionState.cooldown:
        final days = section.daysRemaining ?? 1;
        return PathNodeStyle(
          Icons.check_rounded,
          'Disponível em $days dia${days == 1 ? '' : 's'}',
        );
      case QuizSectionState.completed:
        return const PathNodeStyle(Icons.replay_rounded, 'Jogar de novo');
    }
  }

  static String actionLabel(QuizSectionState state) {
    switch (state) {
      case QuizSectionState.inProgress:
        return 'CONTINUAR';
      case QuizSectionState.completed:
        return 'JOGAR DE NOVO';
      default:
        return 'COMEÇAR';
    }
  }

  static String cardAsset(QuizPathSectionModel section, int index) {
    final left = PathLayout.starOnLeft(index);
    if (section.completed) {
      return 'assets/animations/container_estrela_amarela_${left ? 'esquerdo' : 'direito'}.riv';
    }
    return 'assets/animations/container_estrela_default_${left ? 'esquerda' : 'direita'}.riv';
  }
}

class PathNodeComponent extends StatefulWidget {
  final QuizPathSectionModel section;
  final int index;
  final bool isCurrent;
  final VoidCallback onTap;

  const PathNodeComponent({
    super.key,
    required this.section,
    required this.index,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  State<PathNodeComponent> createState() => _PathNodeComponentState();
}

class _PathNodeComponentState extends State<PathNodeComponent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant PathNodeComponent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    if (widget.isCurrent && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.isCurrent && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final style = PathNodeStyle.of(section);
    final starOnLeft = PathLayout.starOnLeft(widget.index);
    final asset = PathNodeStyle.cardAsset(section, widget.index);

    const edge = PathLayout.cardWidth * 0.06;
    const starSide = PathLayout.cardWidth * 0.46;

    Widget card = GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 80),
        child: Opacity(
          opacity: section.state == QuizSectionState.locked ? 0.55 : 1,
          child: SizedBox(
            width: PathLayout.cardWidth,
            height: PathLayout.cardHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: RiveAnimation.asset(
                    asset,
                    key: ValueKey(asset),
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  left: starOnLeft ? starSide : edge,
                  right: starOnLeft ? edge : starSide,
                  top: 0,
                  bottom: 0,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 8),
                      child: Text(
                        section.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.isCurrent) {
      card = ScaleTransition(
        scale: Tween(
          begin: 1.0,
          end: 1.05,
        ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
        child: card,
      );
    }

    final align = starOnLeft ? Alignment.centerLeft : Alignment.centerRight;
    return Semantics(
      button: true,
      label:
          '${section.title}. ${style.caption ?? PathNodeStyle.actionLabel(section.state).toLowerCase()}',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            card,
            if (style.caption != null)
              Align(
                alignment: align,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        style.icon,
                        size: 14,
                        color: QuizColors.primaryShadow,
                      ),
                      const SizedBox(width: 4),
                      TextAppComponent(
                        value: style.caption!,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: QuizColors.primaryShadow,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
