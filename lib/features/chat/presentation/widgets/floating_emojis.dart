import 'package:flutter/material.dart';
import 'dart:math';

class FloatingEmojis extends StatefulWidget {
  const FloatingEmojis({super.key});

  @override
  State<FloatingEmojis> createState() => _FloatingEmojisState();
}

class _FloatingEmojisState extends State<FloatingEmojis> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Random _random = Random();
  final List<_EmojiData> _emojis = [];

  // Emojis that match Yuki's aesthetic
  final List<String> _emojiTypes = ['🌸', '✨', '💕', '💭', '🌟', '🌷'];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(() {
        setState(() {
          _updateEmojis();
        });
      });
    
    // Initial generation
    for (int i = 0; i < 15; i++) {
      _emojis.add(_createRandomEmoji(initialY: _random.nextDouble()));
    }
    
    _controller.repeat();
  }

  _EmojiData _createRandomEmoji({double? initialY}) {
    return _EmojiData(
      emoji: _emojiTypes[_random.nextInt(_emojiTypes.length)],
      x: _random.nextDouble(),
      y: initialY ?? 1.1, // Start below the screen
      speed: 0.001 + _random.nextDouble() * 0.003, // Vertical speed
      size: 16.0 + _random.nextDouble() * 24.0, // Size between 16 and 40
      driftSpeed: (_random.nextDouble() - 0.5) * 0.002, // Horizontal drift
      opacity: 0.1 + _random.nextDouble() * 0.3, // Very subtle opacity
    );
  }

  void _updateEmojis() {
    for (int i = 0; i < _emojis.length; i++) {
      var e = _emojis[i];
      e.y -= e.speed;
      e.x += e.driftSpeed;
      
      // Wrap around X
      if (e.x > 1.2) e.x = -0.2;
      if (e.x < -0.2) e.x = 1.2;

      // Recycle if it goes off top
      if (e.y < -0.2) {
        _emojis[i] = _createRandomEmoji();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: _emojis.map((e) {
            return Positioned(
              left: e.x * constraints.maxWidth,
              top: e.y * constraints.maxHeight,
              child: Opacity(
                opacity: e.opacity,
                child: Text(
                  e.emoji,
                  style: TextStyle(fontSize: e.size),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _EmojiData {
  final String emoji;
  double x;
  double y;
  final double speed;
  final double size;
  final double driftSpeed;
  final double opacity;

  _EmojiData({
    required this.emoji,
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.driftSpeed,
    required this.opacity,
  });
}
