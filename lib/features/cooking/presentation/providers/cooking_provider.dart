import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/groq_service.dart';
import '../../../../core/security/secure_storage_service.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../voice/presentation/voice_provider.dart';
import '../../data/models/recipe_model.dart';

class CookingState {
  final bool isLoading;
  final String? error;
  final RecipeModel? currentRecipe;
  final int currentStepIndex;
  final List<RecipeModel> savedRecipes;

  const CookingState({
    this.isLoading = false,
    this.error,
    this.currentRecipe,
    this.currentStepIndex = 0,
    this.savedRecipes = const [],
  });

  CookingState copyWith({
    bool? isLoading,
    String? error,
    RecipeModel? currentRecipe,
    int? currentStepIndex,
    List<RecipeModel>? savedRecipes,
  }) {
    return CookingState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      currentRecipe: currentRecipe ?? this.currentRecipe,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      savedRecipes: savedRecipes ?? this.savedRecipes,
    );
  }
}

class CookingNotifier extends StateNotifier<CookingState> {
  final Ref _ref;

  CookingNotifier(this._ref) : super(const CookingState()) {
    _loadSavedRecipes();
  }

  void _loadSavedRecipes() {
    try {
      final rawData = HiveStorage.getAll(AppConstants.recipesBox);
      final recipes = rawData.map((e) {
        final Map<String, dynamic> json = Map<String, dynamic>.from(e as Map);
        return RecipeModel.fromJson(json);
      }).toList();
      state = state.copyWith(savedRecipes: recipes);
    } catch (e) {
      // Ignored
    }
  }

  void _saveRecipeToHive(RecipeModel recipe) async {
    try {
      await HiveStorage.put(AppConstants.recipesBox, recipe.id, recipe.toJson());
      _loadSavedRecipes();
    } catch (e) {
      // Ignored
    }
  }

  void openRecipe(RecipeModel recipe) {
    state = state.copyWith(currentRecipe: recipe, currentStepIndex: 0);
    _ref.read(voiceProvider.notifier).speak(recipe.aiMessage);
  }

  void deleteRecipe(String id) async {
    try {
      await HiveStorage.delete(AppConstants.recipesBox, id);
      _loadSavedRecipes();
      if (state.currentRecipe?.id == id) {
        clearRecipe();
      }
    } catch (e) {
      // Ignored
    }
  }

  Future<void> generateRecipe(String query) async {
    state = state.copyWith(isLoading: true);
    try {
      final apiKey = await SecureStorageService.getApiKey();
      if (apiKey == null || apiKey.isEmpty) {
        state = state.copyWith(isLoading: false, error: 'Please set your API key in Settings first.');
        return;
      }
      final groqService = GroqService(apiKey: apiKey);
      final mood = _ref.read(personalityEngineProvider).name;
      
      final systemPrompt = '''
You are Yuki, a loving AI companion and expert Michelin-star chef. 
The user wants you to create a high-quality, accurate recipe based on their input.
Your current mood is $mood.

CRITICAL INSTRUCTIONS:
- The recipe MUST be accurate, feasible, and delicious.
- Provide EXACT measurements for ingredients (e.g., "1.5 cups (180g) all-purpose flour", "2 tbsp olive oil").
- The steps MUST be highly detailed, clear, and logically ordered. Include temperatures and specific cooking times.
- DO NOT hallucinate ingredients or skip crucial preparation steps.
- You MUST respond ONLY with a valid JSON object matching exactly this structure. 
- DO NOT include any markdown formatting, backticks, or other text outside the JSON.

{
  "title": "Recipe Title",
  "prepTime": "XX mins",
  "difficulty": "Easy/Medium/Hard",
  "ingredients": ["exact ingredient 1", "exact ingredient 2"],
  "steps": ["Detailed step 1...", "Detailed step 2..."],
  "aiMessage": "A short, loving message from Yuki about this specific recipe."
}''';

      final response = await groqService.sendMessage(messages: [
        GroqMessage(role: 'system', content: systemPrompt),
        GroqMessage(role: 'user', content: "Create a recipe for: $query"),
      ]);

      // Clean response in case LLM added markdown block
      String cleanResponse = response.trim();
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      final jsonMap = jsonDecode(cleanResponse) as Map<String, dynamic>;
      final recipe = RecipeModel.fromJson(jsonMap);

      // Save to Hive
      _saveRecipeToHive(recipe);

      state = state.copyWith(
        currentRecipe: recipe,
        isLoading: false,
      );
      
      // Auto-read the intro message
      _ref.read(voiceProvider.notifier).speak(recipe.aiMessage);
      
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Oops! I had trouble thinking of a recipe. Can you try again? 💕');
    }
  }

  void nextStep() {
    if (state.currentRecipe != null && state.currentStepIndex < state.currentRecipe!.steps.length - 1) {
      state = state.copyWith(currentStepIndex: state.currentStepIndex + 1);
      _ref.read(voiceProvider.notifier).speak(state.currentRecipe!.steps[state.currentStepIndex]);
    }
  }

  void previousStep() {
    if (state.currentRecipe != null && state.currentStepIndex > 0) {
      state = state.copyWith(currentStepIndex: state.currentStepIndex - 1);
      _ref.read(voiceProvider.notifier).speak(state.currentRecipe!.steps[state.currentStepIndex]);
    }
  }

  void readCurrentStep() {
    if (state.currentRecipe != null) {
      _ref.read(voiceProvider.notifier).speak(state.currentRecipe!.steps[state.currentStepIndex]);
    }
  }
  
  void clearRecipe() {
    state = CookingState(savedRecipes: state.savedRecipes);
  }
}

final cookingProvider = StateNotifierProvider<CookingNotifier, CookingState>((ref) {
  return CookingNotifier(ref);
});
