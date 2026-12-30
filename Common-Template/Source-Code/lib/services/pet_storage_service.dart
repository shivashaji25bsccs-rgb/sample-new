import 'dart:convert';
import 'dart:io';
import '../models/pet_model.dart';

/// Persists PawCover pet profiles locally as JSON without extra dependencies.
class PetStorageService {
  const PetStorageService();

  File get _storageFile => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}pawcover_pets.json');

  Future<List<PetModel>> loadPets() async {
    try {
      if (!await _storageFile.exists()) return [];
      final raw = await _storageFile.readAsString();
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => PetModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePets(List<PetModel> pets) async {
    try {
      final encoded = jsonEncode(pets.map((p) => p.toJson()).toList());
      await _storageFile.writeAsString(encoded);
    } catch (_) {
      // Avoid crashing if local storage is unavailable.
    }
  }

  Future<List<PetModel>> addPet(PetModel pet) async {
    final pets = await loadPets();
    pets.add(pet);
    await savePets(pets);
    return pets;
  }

  Future<List<PetModel>> updatePet(PetModel updated) async {
    final pets = await loadPets();
    final index = pets.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      pets[index] = updated;
      await savePets(pets);
    }
    return pets;
  }

  Future<List<PetModel>> deletePet(String id) async {
    final pets = await loadPets();
    pets.removeWhere((p) => p.id == id);
    await savePets(pets);
    return pets;
  }
}
