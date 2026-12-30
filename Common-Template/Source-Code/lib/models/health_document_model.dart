/// Represents a veterinary health document associated with a pet.
class HealthDocumentModel {
  const HealthDocumentModel({
    required this.id,
    required this.title,
    required this.category,
    required this.petId,
    required this.petName,
    required this.date,
    this.notes = '',
    this.filePath,
  });

  final String id;
  final String title;
  final String category;
  final String petId;
  final String petName;
  final DateTime date;
  final String notes;
  final String? filePath;

  static const List<String> categories = [
    'Vet Bill',
    'Prescription',
    'Vaccination Certificate',
    'Medical Report',
    'Treatment Record',
  ];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'petId': petId,
        'petName': petName,
        'date': date.toIso8601String(),
        'notes': notes,
        'filePath': filePath,
      };

  factory HealthDocumentModel.fromJson(Map<String, dynamic> json) =>
      HealthDocumentModel(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        petId: json['petId'] as String,
        petName: json['petName'] as String,
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String? ?? '',
        filePath: json['filePath'] as String?,
      );
}
