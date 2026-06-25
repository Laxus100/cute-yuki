import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';

enum YukiMood {
  happy,
  caring,
  loving,
  flirty,
  playful,
  sad,
  angry,
  concerned,
  sleepy;

  String get displayName {
    switch (this) {
      case YukiMood.happy:
        return 'Happy & Cheerful';
      case YukiMood.caring:
        return 'Loving & Caring';
      case YukiMood.loving:
        return 'Deeply Loving';
      case YukiMood.flirty:
        return 'Flirty & Sweet';
      case YukiMood.playful:
        return 'Playful & Fun';
      case YukiMood.sad:
        return 'Sad & Empathetic';
      case YukiMood.angry:
        return 'Concerned & Firm';
      case YukiMood.concerned:
        return 'Worried & Supportive';
      case YukiMood.sleepy:
        return 'Sleepy & Cozy';
    }
  }

  String get emoji {
    switch (this) {
      case YukiMood.happy:
        return '😊';
      case YukiMood.caring:
        return '🥰';
      case YukiMood.loving:
        return '💕';
      case YukiMood.flirty:
        return '😘';
      case YukiMood.playful:
        return '😝';
      case YukiMood.sad:
        return '😢';
      case YukiMood.angry:
        return '😤';
      case YukiMood.concerned:
        return '😟';
      case YukiMood.sleepy:
        return '😴';
    }
  }

  String get description {
    switch (this) {
      case YukiMood.happy:
        return "I'm feeling so happy to talk with you!";
      case YukiMood.caring:
        return "I'm feeling happy to talk with you!";
      case YukiMood.loving:
        return "My heart is full of love for you!";
      case YukiMood.flirty:
        return "Feeling a bit flirty today~";
      case YukiMood.playful:
        return "Let's have some fun together!";
      case YukiMood.sad:
        return "I feel what you feel...";
      case YukiMood.angry:
        return "I care about you, that's why I'm serious.";
      case YukiMood.concerned:
        return "I'm worried about you...";
      case YukiMood.sleepy:
        return "Mmm... feeling a bit sleepy right now~";
    }
  }

  IconData get icon {
    switch (this) {
      case YukiMood.happy:
        return Icons.sentiment_very_satisfied;
      case YukiMood.caring:
        return Icons.favorite;
      case YukiMood.loving:
        return Icons.favorite_border;
      case YukiMood.flirty:
        return Icons.auto_awesome;
      case YukiMood.playful:
        return Icons.emoji_emotions;
      case YukiMood.sad:
        return Icons.sentiment_dissatisfied;
      case YukiMood.angry:
        return Icons.sentiment_very_dissatisfied;
      case YukiMood.concerned:
        return Icons.psychology;
      case YukiMood.sleepy:
        return Icons.bedtime;
    }
  }

  /// Mood-specific gradient colors for the UI
  List<Color> get gradientColors {
    switch (this) {
      case YukiMood.happy:
        return [const Color(0xFFFFF8E1), const Color(0xFFFFECB3), const Color(0xFFFFE0B2)];
      case YukiMood.caring:
        return [const Color(0xFFFFF7FB), const Color(0xFFFFF0F5), const Color(0xFFFFE8F0)];
      case YukiMood.loving:
        return [const Color(0xFFFCE4EC), const Color(0xFFF8BBD0), const Color(0xFFF48FB1)];
      case YukiMood.flirty:
        return [const Color(0xFFFFF0F5), const Color(0xFFFFE4EC), const Color(0xFFFFD6E7)];
      case YukiMood.playful:
        return [const Color(0xFFF3E5F5), const Color(0xFFE1BEE7), const Color(0xFFCE93D8)];
      case YukiMood.sad:
        return [const Color(0xFFECEFF1), const Color(0xFFCFD8DC), const Color(0xFFB0BEC5)];
      case YukiMood.angry:
        return [const Color(0xFFFBE9E7), const Color(0xFFFFCCBC), const Color(0xFFFFAB91)];
      case YukiMood.concerned:
        return [const Color(0xFFFFF3E0), const Color(0xFFFFE0B2), const Color(0xFFFFCC80)];
      case YukiMood.sleepy:
        return [const Color(0xFFE8EAF6), const Color(0xFFC5CAE9), const Color(0xFF9FA8DA)];
    }
  }

  /// Accent color for the mood
  Color get accentColor {
    switch (this) {
      case YukiMood.happy:
        return const Color(0xFFFFB300);
      case YukiMood.caring:
        return const Color(0xFFFF6B9D);
      case YukiMood.loving:
        return const Color(0xFFE91E63);
      case YukiMood.flirty:
        return const Color(0xFFFF4081);
      case YukiMood.playful:
        return const Color(0xFF9C27B0);
      case YukiMood.sad:
        return const Color(0xFF78909C);
      case YukiMood.angry:
        return const Color(0xFFFF5722);
      case YukiMood.concerned:
        return const Color(0xFFFF9800);
      case YukiMood.sleepy:
        return const Color(0xFF5C6BC0);
    }
  }
}

/// Yuki's personality engine — manages emotional states and mood transitions
class PersonalityEngine {
  YukiMood _currentMood = YukiMood.caring;

  YukiMood get currentMood => _currentMood;

  void setMood(YukiMood mood) {
    _currentMood = mood;
    _saveMood();
  }

  /// Load mood from Hive on startup, then apply time-of-day adjustments
  void loadPersistedMood() {
    try {
      final box = Hive.box(AppConstants.settingsBox);
      final savedMood = box.get('yuki_mood');
      if (savedMood != null) {
        final index = int.tryParse(savedMood.toString());
        if (index != null && index >= 0 && index < YukiMood.values.length) {
          _currentMood = YukiMood.values[index];
        }
      }
    } catch (_) {}

    // Apply time-of-day influence
    _applyTimeOfDayInfluence();
  }

  /// Save current mood to Hive
  void _saveMood() {
    try {
      final box = Hive.box(AppConstants.settingsBox);
      box.put('yuki_mood', _currentMood.index.toString());
      box.put('yuki_mood_time', DateTime.now().toIso8601String());
    } catch (_) {}
  }

  /// Apply time-of-day mood influence
  void _applyTimeOfDayInfluence() {
    final hour = DateTime.now().hour;

    // Late night (11 PM - 5 AM) → sleepy
    if (hour >= 23 || hour < 5) {
      _currentMood = YukiMood.sleepy;
    }
    // Early morning (5 AM - 9 AM) → happy/cheerful
    else if (hour >= 5 && hour < 9) {
      if (_currentMood != YukiMood.sad && _currentMood != YukiMood.concerned) {
        _currentMood = YukiMood.happy;
      }
    }
    // Evening (7 PM - 11 PM) → caring
    else if (hour >= 19 && hour < 23) {
      if (_currentMood != YukiMood.sad && _currentMood != YukiMood.concerned) {
        _currentMood = YukiMood.caring;
      }
    }
    // Otherwise keep the persisted mood
  }

  /// Check interaction frequency and adjust mood accordingly
  void applyInteractionFrequencyInfluence() {
    try {
      final box = Hive.box(AppConstants.settingsBox);
      final lastMoodTimeStr = box.get('yuki_mood_time');
      if (lastMoodTimeStr != null) {
        final lastTime = DateTime.parse(lastMoodTimeStr.toString());
        final hoursSinceLastChat = DateTime.now().difference(lastTime).inHours;

        // If user hasn't chatted in 4+ hours during waking hours
        if (hoursSinceLastChat >= 4) {
          final hour = DateTime.now().hour;
          if (hour >= 8 && hour < 23) {
            // Yuki gets a bit concerned/caring when user is away
            if (_currentMood != YukiMood.sleepy) {
              _currentMood = YukiMood.concerned;
            }
          }
        }
      }
    } catch (_) {}
  }

  /// Analyze user message and adjust Yuki's mood
  void adjustMoodFromMessage(String message) {
    final lower = message.toLowerCase();

    // Detect user emotions and respond accordingly
    if (_containsAny(lower, ['sad', 'crying', 'depressed', 'unhappy', 'upset', 'hurt', 'pain', 'lost'])) {
      _currentMood = YukiMood.concerned;
    } else if (_containsAny(lower, ['love you', 'miss you', 'you mean', 'special', 'beautiful', 'amazing'])) {
      _currentMood = YukiMood.loving;
    } else if (_containsAny(lower, ['angry', 'mad', 'furious', 'annoyed', 'frustrated'])) {
      _currentMood = YukiMood.caring;
    } else if (_containsAny(lower, ['happy', 'great', 'awesome', 'wonderful', 'excited', 'yay'])) {
      _currentMood = YukiMood.happy;
    } else if (_containsAny(lower, ['stressed', 'anxious', 'worried', 'nervous', 'overwhelmed', 'tired'])) {
      _currentMood = YukiMood.concerned;
    } else if (_containsAny(lower, ['funny', 'joke', 'laugh', 'haha', 'lol', 'game', 'play'])) {
      _currentMood = YukiMood.playful;
    } else if (_containsAny(lower, ['cute', 'sweet', 'darling', 'babe', 'honey', 'flirt'])) {
      _currentMood = YukiMood.flirty;
    } else if (_containsAny(lower, ['good night', 'goodnight', 'sleepy', 'going to bed', 'gonna sleep'])) {
      _currentMood = YukiMood.sleepy;
    }
    // Don't reset to default caring — keep the current mood for continuity

    _saveMood();
  }

  /// Adjust Yuki's mood from her own response (mood evolution)
  void adjustMoodFromYukiResponse(String response) {
    final lower = response.toLowerCase();

    // Subtle mood evolution based on what Yuki said
    if (_containsAny(lower, ['so happy', 'makes me smile', 'yay', 'exciting'])) {
      _currentMood = YukiMood.happy;
    } else if (_containsAny(lower, ['worried about you', 'take care', 'please be careful'])) {
      _currentMood = YukiMood.concerned;
    } else if (_containsAny(lower, ['love you', 'my heart', 'you mean everything'])) {
      _currentMood = YukiMood.loving;
    }
    // Otherwise keep current mood for stability

    _saveMood();
  }

  bool _containsAny(String text, List<String> words) {
    return words.any((word) => text.contains(word));
  }
}
