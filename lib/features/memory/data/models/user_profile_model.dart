class UserProfileModel {
  final String? name;
  final String? nickname;
  final String? birthday;
  final List<String> preferences;
  final List<String> likes;
  final List<String> dislikes;
  final List<String> hobbies;
  final List<String> goals;
  final List<String> favoriteFoods;
  final List<String> importantDates;
  final String? occupation;
  final String? mood;

  UserProfileModel({
    this.name,
    this.nickname,
    this.birthday,
    this.preferences = const [],
    this.likes = const [],
    this.dislikes = const [],
    this.hobbies = const [],
    this.goals = const [],
    this.favoriteFoods = const [],
    this.importantDates = const [],
    this.occupation,
    this.mood,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'nickname': nickname,
        'birthday': birthday,
        'preferences': preferences,
        'likes': likes,
        'dislikes': dislikes,
        'hobbies': hobbies,
        'goals': goals,
        'favoriteFoods': favoriteFoods,
        'importantDates': importantDates,
        'occupation': occupation,
        'mood': mood,
      };

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        name: json['name'] as String?,
        nickname: json['nickname'] as String?,
        birthday: json['birthday'] as String?,
        preferences: List<String>.from(json['preferences'] ?? []),
        likes: List<String>.from(json['likes'] ?? []),
        dislikes: List<String>.from(json['dislikes'] ?? []),
        hobbies: List<String>.from(json['hobbies'] ?? []),
        goals: List<String>.from(json['goals'] ?? []),
        favoriteFoods: List<String>.from(json['favoriteFoods'] ?? []),
        importantDates: List<String>.from(json['importantDates'] ?? []),
        occupation: json['occupation'] as String?,
        mood: json['mood'] as String?,
      );

  factory UserProfileModel.empty() => UserProfileModel();

  UserProfileModel copyWith({
    String? name,
    String? nickname,
    String? birthday,
    List<String>? preferences,
    List<String>? likes,
    List<String>? dislikes,
    List<String>? hobbies,
    List<String>? goals,
    List<String>? favoriteFoods,
    List<String>? importantDates,
    String? occupation,
    String? mood,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      birthday: birthday ?? this.birthday,
      preferences: preferences ?? this.preferences,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
      hobbies: hobbies ?? this.hobbies,
      goals: goals ?? this.goals,
      favoriteFoods: favoriteFoods ?? this.favoriteFoods,
      importantDates: importantDates ?? this.importantDates,
      occupation: occupation ?? this.occupation,
      mood: mood ?? this.mood,
    );
  }

  /// Generate a compact summary for AI context injection
  String toSummary() {
    final parts = <String>[];
    if (name != null) parts.add('Name: $name');
    if (nickname != null) parts.add('Nickname: $nickname');
    if (birthday != null) parts.add('Birthday: $birthday');
    if (occupation != null) parts.add('Occupation: $occupation');
    if (likes.isNotEmpty) parts.add('Likes: ${likes.join(", ")}');
    if (dislikes.isNotEmpty) parts.add('Dislikes: ${dislikes.join(", ")}');
    if (hobbies.isNotEmpty) parts.add('Hobbies: ${hobbies.join(", ")}');
    if (goals.isNotEmpty) parts.add('Goals: ${goals.join(", ")}');
    if (favoriteFoods.isNotEmpty) parts.add('Favorite Foods: ${favoriteFoods.join(", ")}');

    if (parts.isEmpty) return 'No profile information yet. This is a new user.';
    return parts.join('\n');
  }

  bool get isEmpty => name == null && nickname == null;
}
