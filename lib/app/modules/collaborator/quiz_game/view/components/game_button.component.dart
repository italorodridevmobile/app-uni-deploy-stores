import 'package:flutter/material.dart';

import '../../../../utils/components/text_app.component.dart';
import 'quiz_colors.dart';

class GameButtonComponent extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color shadowColor;
  final Color textColor;
  final bool isLoading;
  final double height;

  const GameButtonComponent({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = QuizColors.primary,
    this.shadowColor = QuizColors.primaryShadow,
    this.textColor = Colors.white,
    this.isLoading = false,
    this.height = 52,
  });

  @override
  State<GameButtonComponent> createState() => _GameButtonComponentState();
}

class _GameButtonComponentState extends State<GameButtonComponent> {
  static const double _depth = 4;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (_enabled && _pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final face = _enabled ? widget.color : QuizColors.locked;
    final base = _enabled ? widget.shadowColor : QuizColors.lockedShadow;
    final text = _enabled ? widget.textColor : QuizColors.lockedIcon;
    final offset = _pressed ? _depth : 0.0;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: _enabled ? widget.onPressed : null,
        child: SizedBox(
          height: widget.height + _depth,
          child: Stack(
            children: [
              Positioned.fill(
                top: _depth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 60),
                left: 0,
                right: 0,
                top: offset,
                height: widget.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: face,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: widget.isLoading
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: text,
                            ),
                          )
                        : TextAppComponent(
                            value: widget.label.toUpperCase(),
                            color: text,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
