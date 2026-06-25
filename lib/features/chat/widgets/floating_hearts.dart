import 'dart:math';
import 'package:flutter/material.dart';

/// Floating hearts animation overlay for the chat screen
class FloatingHearts extends StatefulWidget {
  final bool isActive;

  const FloatingHearts({super.key, this.isActive = true});

  @override
  State<FloatingHearts> createState() => _FloatingHeartsState();
}

class _FloatingHeartsState extends State<FloatingHearts>
    with TickerProviderStateMixin {
  final List<_HeartParticle> _hearts = [];
  final Random _random = Random();
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_updateHearts);

    if (widget.isActive) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    _controller.repeat();
    _addHeart();
  }

  void _addHeart() {
    if (!mounted || !widget.isActive) return;

    setState(() {
      _hearts.add(_HeartParticle(
        x: _random.nextDouble(),
        y: 1.0,
        size: 12 + _random.nextDouble() * 16,
        speed: 0.003 + _random.nextDouble() * 0.005,
        opacity: 0.4 + _random.nextDouble() * 0.5,
        wobble: _random.nextDouble() * 2 * pi,
        wobbleSpeed: 0.02 + _random.nextDouble() * 0.03,
        heartChar: _heartChars[_random.nextInt(_heartChars.length)],
      ));
    });

    // Add new heart every 2-4 seconds
    Future.delayed(
      Duration(milliseconds: 2000 + _random.nextInt(2000)),
      _addHeart,
    );
  }

  static const _heartChars = ['💕', '💗', '💖', '💘', '💝', '🩷', '🌸', '✨'];

  void _updateHearts() {
    if (!mounted) return;
    setState(() {
      for (int i = _hearts.length - 1; i >= 0; i--) {
        _hearts[i].y -= _hearts[i].speed;
        _hearts[i].wobble += _hearts[i].wobbleSpeed;
        _hearts[i].opacity -= 0.002;

        if (_hearts[i].y < -0.1 || _hearts[i].opacity <= 0) {
          _hearts.removeAt(i);
        }
      }
    });
  }

  @override
  void didUpdateWidget(FloatingHearts oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _startAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) return const SizedBox.shrink();

    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _HeartPainter(_hearts),
          child: Stack(
            children: _hearts.map((heart) {
              final screenWidth = MediaQuery.of(context).size.width;
              final screenHeight = MediaQuery.of(context).size.height;
              final wobbleOffset = sin(heart.wobble) * 20;

              return Positioned(
                left: heart.x * screenWidth + wobbleOffset,
                top: heart.y * screenHeight,
                child: Opacity(
                  opacity: heart.opacity.clamp(0.0, 1.0),
                  child: Text(
                    heart.heartChar,
                    style: TextStyle(fontSize: heart.size),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _HeartPainter extends CustomPainter {
  final List<_HeartParticle> hearts;
  _HeartPainter(this.hearts);

  @override
  void paint(Canvas canvas, Size size) {
    // Hearts are rendered as Text widgets, this painter is a no-op
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _HeartParticle {
  double x;
  double y;
  double size;
  double speed;
  double opacity;
  double wobble;
  double wobbleSpeed;
  String heartChar;

  _HeartParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.wobble,
    required this.wobbleSpeed,
    required this.heartChar,
  });
}
