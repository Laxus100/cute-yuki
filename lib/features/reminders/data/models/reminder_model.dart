class ReminderModel {
  final String id;
  final String title;
  final DateTime dateTime;
  final bool isActive;
  final bool isRecurring;
  final String? recurrencePattern; // daily, weekly, etc.

  ReminderModel({
    required this.id,
    required this.title,
    required this.dateTime,
    this.isActive = true,
    this.isRecurring = false,
    this.recurrencePattern,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateTime': dateTime.toIso8601String(),
        'isActive': isActive,
        'isRecurring': isRecurring,
        'recurrencePattern': recurrencePattern,
      };

  factory ReminderModel.fromJson(Map<String, dynamic> json) => ReminderModel(
        id: json['id'] as String,
        title: json['title'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        isActive: json['isActive'] as bool? ?? true,
        isRecurring: json['isRecurring'] as bool? ?? false,
        recurrencePattern: json['recurrencePattern'] as String?,
      );

  ReminderModel copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    bool? isActive,
    bool? isRecurring,
    String? recurrencePattern,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      isActive: isActive ?? this.isActive,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrencePattern: recurrencePattern ?? this.recurrencePattern,
    );
  }
}
