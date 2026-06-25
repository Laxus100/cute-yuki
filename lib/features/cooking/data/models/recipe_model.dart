import 'package:uuid/uuid.dart';

class RecipeModel {
  final String id;
  final String title;
  final String prepTime;
  final String difficulty;
  final List<String> ingredients;
  final List<String> steps;
  final String aiMessage; // Yuki's intro message

  RecipeModel({
    String? id,
    required this.title,
    required this.prepTime,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
    required this.aiMessage,
  }) : id = id ?? const Uuid().v4();

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String?,
      title: json['title'] as String? ?? 'Delicious Recipe',
      prepTime: json['prepTime'] as String? ?? '30 mins',
      difficulty: json['difficulty'] as String? ?? 'Easy',
      ingredients: (json['ingredients'] as List?)?.map((e) => e.toString()).toList() ?? [],
      steps: (json['steps'] as List?)?.map((e) => e.toString()).toList() ?? [],
      aiMessage: json['aiMessage'] as String? ?? 'Here is a yummy recipe for you! 💕',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'prepTime': prepTime,
      'difficulty': difficulty,
      'ingredients': ingredients,
      'steps': steps,
      'aiMessage': aiMessage,
    };
  }
}
