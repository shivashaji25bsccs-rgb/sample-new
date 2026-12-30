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
    this.fileName,
    this.fileExtension,
    this.fileSizeBytes,
  });

  final String id;
  final String title;
  final String category;
  final String petId;
  final String petName;
  final DateTime date;
  final String notes;
  final String? filePath;
  final String? fileName;
  final String? fileExtension;
  final int? fileSizeBytes;

  static const List<String> categories = [
    'Vet Bill',
    'Prescription',
    'Vaccination Certificate',
    'Medical Report',
    'Treatment Record',
  ];

  static const List<String> supportedExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  static bool isSupportedExtension(String ext) =>
      supportedExtensions.contains(ext.toLowerCase().replaceFirst('.', ''));

  bool get isImage {
    final ext = (fileExtension ?? '').toLowerCase();
    return ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp';
  }

  String get formattedSize {
    final bytes = fileSizeBytes;
    if (bytes == null) return 'Unknown size';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'petId': petId,
        'petName': petName,
        'date': date.toIso8601String(),
        'notes': notes,
        'filePath': filePath,
        'fileName': fileName,
        'fileExtension': fileExtension,
        'fileSizeBytes': fileSizeBytes,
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
        fileName: json['fileName'] as String?,
        fileExtension: json['fileExtension'] as String?,
        fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt(),
      );
}
