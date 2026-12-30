/// Represents a pet covered or quoted under PawCover.
class PetModel {
  const PetModel({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.dateOfBirth,
    required this.gender,
    required this.weightKg,
    this.photoPath,
  });

  final String id;
  final String name;
  final String species;
  final String breed;
  final DateTime dateOfBirth;
  final String gender;
  final double weightKg;
  final String? photoPath;

  int get ageYears {
    final now = DateTime.now();
    int years = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      years--;
    }
    return years < 0 ? 0 : years;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'breed': breed,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'gender': gender,
        'weightKg': weightKg,
        'photoPath': photoPath,
      };

  factory PetModel.fromJson(Map<String, dynamic> json) => PetModel(
        id: json['id'] as String,
        name: json['name'] as String,
        species: json['species'] as String,
        breed: json['breed'] as String,
        dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
        gender: json['gender'] as String? ?? 'Unknown',
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0.0,
        photoPath: json['photoPath'] as String?,
      );
}
