/// Represents a locally stored PawCover reminder.
class ReminderModel {
  const ReminderModel({
    required this.id,
    required this.title,
    required this.category,
    required this.dueDate,
    this.petName = '',
    this.notes = '',
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String category;
  final DateTime dueDate;
  final String petName;
  final String notes;
  final bool isCompleted;

  static const List<String> categories = [
    'Vaccination',
    'Policy Renewal',
    'Document Follow-up',
    'Claim Reminder',
  ];

  ReminderModel copyWith({
    String? title,
    String? category,
    DateTime? dueDate,
    String? petName,
    String? notes,
    bool? isCompleted,
  }) =>
      ReminderModel(
        id: id,
        title: title ?? this.title,
        category: category ?? this.category,
        dueDate: dueDate ?? this.dueDate,
        petName: petName ?? this.petName,
        notes: notes ?? this.notes,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'dueDate': dueDate.toIso8601String(),
        'petName': petName,
        'notes': notes,
        'isCompleted': isCompleted,
      };

  factory ReminderModel.fromJson(Map<String, dynamic> json) => ReminderModel(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        petName: json['petName'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
