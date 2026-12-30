/// Represents a locally stored PawCover insurance claim linked to a pet.
class ClaimModel {
  const ClaimModel({
    required this.id,
    required this.petId,
    required this.petName,
    required this.planName,
    required this.treatmentDate,
    required this.vetClinic,
    required this.claimedAmount,
    required this.description,
    required this.referenceNumber,
    this.attachedDocumentIds = const [],
    this.status = 'Draft',
    this.notes = '',
    this.changeHistory = const [],
    required this.createdAt,
  });

  final String id;
  final String petId;
  final String petName;
  final String planName;
  final DateTime treatmentDate;
  final String vetClinic;
  final double claimedAmount;
  final String description;
  final String referenceNumber;
  final List<String> attachedDocumentIds;
  final String status;
  final String notes;
  final List<String> changeHistory;
  final DateTime createdAt;

  static const List<String> statuses = [
    'Draft',
    'Submitted',
    'Under Review',
    'Approved',
    'Rejected',
    'Paid',
  ];

  ClaimModel copyWith({
    String? vetClinic,
    double? claimedAmount,
    String? description,
    String? referenceNumber,
    List<String>? attachedDocumentIds,
    String? status,
    String? notes,
    List<String>? changeHistory,
  }) =>
      ClaimModel(
        id: id,
        petId: petId,
        petName: petName,
        planName: planName,
        treatmentDate: treatmentDate,
        vetClinic: vetClinic ?? this.vetClinic,
        claimedAmount: claimedAmount ?? this.claimedAmount,
        description: description ?? this.description,
        referenceNumber: referenceNumber ?? this.referenceNumber,
        attachedDocumentIds: attachedDocumentIds ?? this.attachedDocumentIds,
        status: status ?? this.status,
        notes: notes ?? this.notes,
        changeHistory: changeHistory ?? this.changeHistory,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'petName': petName,
        'planName': planName,
        'treatmentDate': treatmentDate.toIso8601String(),
        'vetClinic': vetClinic,
        'claimedAmount': claimedAmount,
        'description': description,
        'referenceNumber': referenceNumber,
        'attachedDocumentIds': attachedDocumentIds,
        'status': status,
        'notes': notes,
        'changeHistory': changeHistory,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ClaimModel.fromJson(Map<String, dynamic> json) => ClaimModel(
        id: json['id'] as String,
        petId: json['petId'] as String,
        petName: json['petName'] as String,
        planName: json['planName'] as String,
        treatmentDate: DateTime.parse(json['treatmentDate'] as String),
        vetClinic: json['vetClinic'] as String,
        claimedAmount: (json['claimedAmount'] as num).toDouble(),
        description: json['description'] as String,
        referenceNumber: json['referenceNumber'] as String,
        attachedDocumentIds:
            (json['attachedDocumentIds'] as List<dynamic>? ?? [])
                .cast<String>(),
        status: json['status'] as String? ?? 'Draft',
        notes: json['notes'] as String? ?? '',
        changeHistory: (json['changeHistory'] as List<dynamic>? ?? [])
            .cast<String>(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
