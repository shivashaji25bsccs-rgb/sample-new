import 'dart:convert';
import 'dart:io';
import '../models/health_document_model.dart';

/// Persists PawCover veterinary health documents locally as JSON.
/// Ready to store Android file-picker paths once a file-picker plugin is added.
class DocumentStorageService {
  const DocumentStorageService();

  File get _file => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}pawcover_documents.json');

  Future<List<HealthDocumentModel>> loadDocuments() async {
    try {
      if (!await _file.exists()) return [];
      final raw = await _file.readAsString();
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => HealthDocumentModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveDocuments(List<HealthDocumentModel> docs) async {
    try {
      await _file.writeAsString(
        jsonEncode(docs.map((d) => d.toJson()).toList()),
      );
    } catch (_) {
      // Avoid crashing if local storage is unavailable.
    }
  }

  Future<List<HealthDocumentModel>> addDocument(HealthDocumentModel doc) async {
    final docs = await loadDocuments();
    docs.add(doc);
    await saveDocuments(docs);
    return docs;
  }

  Future<List<HealthDocumentModel>> deleteDocument(String id) async {
    final docs = await loadDocuments();
    docs.removeWhere((d) => d.id == id);
    await saveDocuments(docs);
    return docs;
  }
}
