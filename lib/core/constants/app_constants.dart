class AppConstants {
  static const String appName = 'Yuki';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Always here for you 💕';
  
  // Hive Box Names
  static const String messagesBox = 'messages';
  static const String memoriesBox = 'memories';
  static const String userProfileBox = 'user_profile';
  static const String remindersBox = 'reminders';
  static const String summariesBox = 'summaries';
  static const String settingsBox = 'settings';
  static const String relationshipBox = 'relationship';
  static const String recipesBox = 'recipes_box';
  static const String proactiveBox = 'proactive_box';

  // Secure Storage Keys
  static const String apiKeyKey = 'groq_api_key';
  static const String userNameKey = 'user_name';

  // Default Location
  static const String defaultCity = 'Mumbai';
  static const String defaultState = 'Maharashtra';
  static const String defaultCountry = 'India';
  static const double defaultLatitude = 19.0760;
  static const double defaultLongitude = 72.8777;

  // Chat
  static const int maxRecentMessages = 10;
  static const int maxRelevantMemories = 3;
  static const int maxTokenBudget = 2000;

  // Re-engagement Notification Intervals (in minutes)
  static const int reengageAfter1Hour = 60;
  static const int reengageAfter4Hours = 240;
  static const int reengageAfter1Day = 1440;

  // Re-engagement Messages
  static const List<String> reengageMessages = [
    "I miss talking with you ❤️",
    "How is your day going? 🌸",
    "Thinking about you today 💕",
    "Hey! Just wanted to check on you 🥰",
    "I hope you're having a wonderful day 🌷",
  ];

  // Quick Reply Suggestions
  static const List<String> quickReplies = [
    "I love you ❤️",
    "Tell me a story 📖",
    "Cheer me up 😊",
    "Good morning ☀️",
    "I'm feeling sad 😢",
    "What should I eat? 🍕",
  ];
}
