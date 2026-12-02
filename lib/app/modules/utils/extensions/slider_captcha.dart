import 'dart:math';

import 'package:flutter/material.dart';

import '../../../config/colors/colors.dart';
import '../../../config/fonts/fonts.dart';

class SliderCaptcha extends StatefulWidget {
  const SliderCaptcha({
    super.key,
    required this.onVerified,
    this.onMaxFailures,
    this.lockedLabel = 'Valide sua biometria para entrar',
    this.lockedIcon = Icons.fingerprint_rounded,
    this.title = 'Etapa de segurança',
    this.subtitle = 'Resolva o quebra-cabeça encaixando a peça.',
    this.images = const ['assets/images/captcha.jpeg'],
    this.tolerance = 6,
    this.minDragDuration = const Duration(milliseconds: 300),
    this.maxFailures = 3,
    this.random,
    this.debugHoles,
  }) : assert(images.length > 0);

  final VoidCallback onVerified;

  final VoidCallback? onMaxFailures;

  final String lockedLabel;
  final IconData lockedIcon;

  final String title;
  final String subtitle;

  final List<String> images;

  final double tolerance;

  final Duration minDragDuration;

  final int maxFailures;

  @visibleForTesting
  final Random? random;

  @visibleForTesting
  final List<Offset>? debugHoles;

  static Offset? _lastHole;

  static const double minDistanceX = 0.25;
  static const double minDistanceY = 0.20;

  @visibleForTesting
  static Offset? get debugLastHole => _lastHole;

  @visibleForTesting
  static void debugResetHistory() {
    _lastHole = null;
    _lastVariant = null;
  }

  static int? _lastVariant;

  @visibleForTesting
  static int? get debugLastVariant => _lastVariant;

  @override
  State<SliderCaptcha> createState() => _SliderCaptchaState();
}

class _SliderCaptchaState extends State<SliderCaptcha>
    with SingleTickerProviderStateMixin {
  static const double _trackHeight = 52;
  static const double _thumbSize = _trackHeight - 8;

  late final Random _random = widget.random ?? Random.secure();
  late final AnimationController _snapBack;

  int _challenge = 0;
  late String _image;
  late Offset _hole;
  late int _variant;

  double _offset = 0;
  double _snapFrom = 0;
  double _maxOffset = 0;
  Duration? _dragStart;
  Duration? _lastMove;

  bool _verified = false;
  bool _locked = false;
  int _failures = 0;

  bool get _inactive => _verified || _locked;
  String? _message;

  @override
  void initState() {
    super.initState();
    _snapBack =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 250),
        )..addListener(() {
          final t = Curves.easeOut.transform(_snapBack.value);
          setState(() => _offset = _snapFrom * (1 - t));
        });
    _newChallenge(initial: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final path in widget.images) {
      precacheImage(AssetImage(path), context).catchError((_) {});
    }
  }

  @override
  void dispose() {
    _snapBack.dispose();
    super.dispose();
  }

  void _newChallenge({bool initial = false}) {
    final debug = widget.debugHoles;
    final Offset hole = (debug != null && debug.isNotEmpty)
        ? debug[_challenge % debug.length]
        : _drawHole(SliderCaptcha._lastHole);
    SliderCaptcha._lastHole = hole;
    final variant = _random.nextInt(4);
    SliderCaptcha._lastVariant = variant;
    final image = widget.images[_random.nextInt(widget.images.length)];

    void apply() {
      _challenge++;
      _hole = hole;
      _variant = variant;
      _image = image;
      _offset = 0;
      _snapBack.stop();
    }

    if (initial) {
      apply();
    } else {
      setState(apply);
    }
  }

  Offset _drawHole(Offset? last) {
    Offset candidate() => Offset(
      0.45 + _random.nextDouble() * 0.5,
      0.1 + _random.nextDouble() * 0.8,
    );

    if (last == null) return candidate();

    bool farEnough(Offset o) =>
        (o.dx - last.dx).abs() >= SliderCaptcha.minDistanceX ||
        (o.dy - last.dy).abs() >= SliderCaptcha.minDistanceY;

    for (var i = 0; i < 20; i++) {
      final o = candidate();
      if (farEnough(o)) return o;
    }
    return Offset(
      last.dx > 0.7
          ? 0.45 + _random.nextDouble() * 0.1
          : 0.85 + _random.nextDouble() * 0.1,
      last.dy > 0.5
          ? 0.1 + _random.nextDouble() * 0.15
          : 0.75 + _random.nextDouble() * 0.15,
    );
  }

  void _onDragStart(DragStartDetails details) {
    if (_inactive) return;
    _snapBack.stop();
    _dragStart = details.sourceTimeStamp;
    _lastMove = details.sourceTimeStamp;
    setState(() => _message = null);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_inactive) return;
    _dragStart ??= details.sourceTimeStamp;
    _lastMove = details.sourceTimeStamp ?? _lastMove;
    setState(() {
      _offset = (_offset + details.delta.dx).clamp(0.0, _maxOffset);
    });
  }

  void _onDragEnd(DragEndDetails _, double travel) {
    if (_inactive) return;

    final progress = _maxOffset == 0 ? 0.0 : _offset / _maxOffset;
    final pieceX = progress * travel;
    final holeX = _hole.dx * travel;
    final fits = (pieceX - holeX).abs() <= widget.tolerance;
    final elapsed = (_dragStart != null && _lastMove != null)
        ? _lastMove! - _dragStart!
        : Duration.zero;

    if (fits && elapsed >= widget.minDragDuration) {
      _complete();
      return;
    }

    if (fits) {
      _message = 'Muito rápido. Arraste novamente, com calma.';
    } else {
      _failures++;
      if (_failures >= widget.maxFailures) {
        final onMax = widget.onMaxFailures;
        if (onMax != null) {
          setState(() {
            _locked = true;
            _offset = 0;
            _message = null;
          });
          _snapBack.stop();
          onMax();
          return;
        }
        _failures = 0;
        _message = 'Novo desafio. Encaixe a peça no lugar indicado.';
        _newChallenge();
        return;
      }
      _message = 'Encaixe a peça no lugar indicado.';
    }
    _snapFrom = _offset;
    _snapBack.forward(from: 0);
  }

  void _complete() {
    setState(() {
      _verified = true;
      _message = null;
      _offset = _hole.dx * _maxOffset;
    });
    widget.onVerified();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(),
        const SizedBox(height: 12),
        Semantics(
          button: true,
          enabled: !_inactive,
          label: _verified
              ? 'Verificação concluída'
              : _locked
              ? widget.lockedLabel
              : 'Verificação: arraste para encaixar a peça',
          onTap: _inactive ? null : _complete,
          excludeSemantics: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = w / 1.5;
              final side = w * 0.16;
              final knob = side * 0.2;
              final boxW = side + knob;
              final boxH = side + knob;
              final travelX = max(0.0, w - boxW);
              final travelY = max(0.0, h - boxH);
              _maxOffset = max(0.0, w - _thumbSize - 8);

              final holeX = _hole.dx * travelX;
              final holeY = _hole.dy * travelY;
              final progress = _maxOffset == 0 ? 0.0 : _offset / _maxOffset;
              final pieceX = _verified ? holeX : progress * travelX;
              final shape = _PieceShape(
                side: side,
                knob: knob,
                variant: _variant,
              );

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: w,
                      height: h,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _photo(w, h),
                          Positioned(
                            key: const ValueKey('slider_captcha_hole'),
                            left: holeX,
                            top: holeY,
                            width: boxW,
                            height: boxH,
                            child: CustomPaint(painter: _HolePainter(shape)),
                          ),
                          Positioned(
                            key: const ValueKey('slider_captcha_piece'),
                            left: pieceX,
                            top: holeY,
                            width: boxW,
                            height: boxH,
                            child: _piece(shape, w, h, holeX, holeY),
                          ),
                          if (_verified)
                            Positioned.fill(
                              child: Container(
                                color: AppColor.pantone348C.withValues(
                                  alpha: 0.25,
                                ),
                                alignment: Alignment.center,
                                child: const CircleAvatar(
                                  radius: 26,
                                  backgroundColor: AppColor.pantone348C,
                                  child: Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 34,
                                  ),
                                ),
                              ),
                            )
                          else if (!_locked)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Material(
                                color: Colors.black.withValues(alpha: 0.35),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  key: const ValueKey('slider_captcha_refresh'),
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    _message = null;
                                    _newChallenge();
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(
                                      Icons.refresh_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _track(w, progress, travelX),
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppFont.UnimedSans,
                          fontSize: 12,
                          color: AppColor.pantone1585C,
                        ),
                      ),
                    ),
                  if (!_verified) _attemptsLabel(),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _attemptsLabel() {
    final remaining = max(0, widget.maxFailures - _failures);
    final warn = remaining <= 1;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            remaining == 0 ? widget.lockedIcon : Icons.info_outline_rounded,
            size: remaining == 0 ? 16 : 14,
            color: warn ? AppColor.pantone1585C : AppColor.neutral1,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              remaining == 0
                  ? widget.lockedLabel
                  : remaining == 1
                  ? 'Você tem 1 tentativa'
                  : 'Você tem $remaining tentativas',
              key: const ValueKey('slider_captcha_attempts'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFont.UnimedSans,
                fontSize: 12,
                fontWeight: warn ? FontWeight.bold : FontWeight.normal,
                color: warn ? AppColor.pantone1585C : AppColor.neutral1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColor.pantone348C.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.verified_user_rounded,
            color: AppColor.pantone348C,
            size: 22,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontFamily: AppFont.UnimedSans,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColor.pantone7722C,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                style: TextStyle(
                  fontFamily: AppFont.UnimedSans,
                  fontSize: 13,
                  color: AppColor.neutral1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _photo(double w, double h) => Image.asset(
    _image,
    width: w,
    height: h,
    fit: BoxFit.cover,
    gaplessPlayback: true,
    errorBuilder: (_, __, ___) =>
        Container(width: w, height: h, color: AppColor.highlight8),
  );

  Widget _piece(
    _PieceShape shape,
    double w,
    double h,
    double holeX,
    double holeY,
  ) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _PieceShadowPainter(shape)),
        ),
        Positioned.fill(
          child: ClipPath(
            clipper: _PieceClipper(shape),
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: w,
              maxWidth: w,
              minHeight: h,
              maxHeight: h,
              child: Transform.translate(
                offset: Offset(-holeX, -holeY),
                child: _photo(w, h),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(painter: _PieceBorderPainter(shape)),
        ),
      ],
    );
  }

  Widget _track(double w, double progress, double travel) {
    return Container(
      height: _trackHeight,
      decoration: BoxDecoration(
        color: _verified ? AppColor.highlight8 : AppColor.neutral4,
        borderRadius: BorderRadius.circular(_trackHeight / 2),
        border: Border.all(
          color: _verified ? AppColor.pantone348C : AppColor.neutral2,
        ),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: _offset + _thumbSize + 8,
              decoration: BoxDecoration(
                color: AppColor.pantone348C.withValues(
                  alpha: _verified ? 0.18 : 0.12,
                ),
                borderRadius: BorderRadius.circular(_trackHeight / 2),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(left: _thumbSize + 12, right: 12),
              child: Center(
                child: Opacity(
                  opacity: _verified ? 1 : (1 - progress * 1.6).clamp(0.0, 1.0),
                  child: Text(
                    _verified
                        ? 'Verificado com sucesso'
                        : 'Arraste o botão para encaixar a peça!',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFont.UnimedSans,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _verified
                          ? AppColor.pantone348C
                          : AppColor.neutral1,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 4 + _offset,
            child: GestureDetector(
              key: const ValueKey('slider_captcha_thumb'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: _onDragStart,
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: (d) => _onDragEnd(d, travel),
              child: Container(
                width: _thumbSize,
                height: _thumbSize,
                decoration: const BoxDecoration(
                  color: AppColor.pantone348C,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  _verified
                      ? Icons.check_rounded
                      : Icons.arrow_forward_ios_outlined,
                  color: Colors.white,
                  size: _thumbSize * 0.55,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PieceShape {
  const _PieceShape({required this.side, required this.knob, this.variant = 0});

  final double side;
  final double knob;
  final int variant;

  bool get knobTop => variant & 1 == 0;
  bool get knobRight => variant & 2 == 0;

  Path path() {
    final s = side;
    final r = knob;
    final radius = Radius.circular(r);
    final ox = knobRight ? 0.0 : r;
    final oy = knobTop ? r : 0.0;
    final cx = ox + s / 2;
    final cy = oy + s / 2;

    final p = Path()..moveTo(ox, oy);
    if (knobTop) {
      p
        ..lineTo(cx - r, oy)
        ..arcToPoint(Offset(cx + r, oy), radius: radius);
    }
    p.lineTo(ox + s, oy);
    if (knobRight) {
      p
        ..lineTo(ox + s, cy - r)
        ..arcToPoint(Offset(ox + s, cy + r), radius: radius);
    }
    p.lineTo(ox + s, oy + s);
    if (!knobTop) {
      p
        ..lineTo(cx + r, oy + s)
        ..arcToPoint(Offset(cx - r, oy + s), radius: radius);
    }
    p.lineTo(ox, oy + s);
    if (!knobRight) {
      p
        ..lineTo(ox, cy + r)
        ..arcToPoint(Offset(ox, cy - r), radius: radius);
    }
    return p..close();
  }

  @override
  bool operator ==(Object other) =>
      other is _PieceShape &&
      other.side == side &&
      other.knob == knob &&
      other.variant == variant;

  @override
  int get hashCode => Object.hash(side, knob, variant);
}

class _PieceClipper extends CustomClipper<Path> {
  _PieceClipper(this.shape);
  final _PieceShape shape;

  @override
  Path getClip(Size size) => shape.path();

  @override
  bool shouldReclip(_PieceClipper old) => old.shape != shape;
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.shape);
  final _PieceShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.path();
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: 0.6));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.shape != shape;
}

class _PieceShadowPainter extends CustomPainter {
  _PieceShadowPainter(this.shape);
  final _PieceShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawShadow(shape.path(), Colors.black, 4, false);
  }

  @override
  bool shouldRepaint(_PieceShadowPainter old) => old.shape != shape;
}

class _PieceBorderPainter extends CustomPainter {
  _PieceBorderPainter(this.shape);
  final _PieceShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      shape.path(),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_PieceBorderPainter old) => old.shape != shape;
}
