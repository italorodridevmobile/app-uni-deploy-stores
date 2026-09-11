import 'package:flutter/material.dart';

class ScannerLineComponent extends StatefulWidget {
  const ScannerLineComponent({super.key});

  @override
  State<ScannerLineComponent> createState() => _ScannerLineComponentState();
}

class _ScannerLineComponentState extends State<ScannerLineComponent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: -150,
      end: 150,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: Container(width: 170, height: 2, color: Colors.greenAccent),
        );
      },
    );
  }
}
