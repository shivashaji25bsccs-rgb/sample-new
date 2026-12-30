import 'dart:convert';
import 'dart:io';
import '../models/claim_model.dart';

/// Persists PawCover insurance claim records locally as JSON.
class ClaimStorageService {
  const ClaimStorageService();

  File get _file => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}pawcover_claims.json');

  Future<List<ClaimModel>> loadClaims() async {
    try {
      if (!await _file.exists()) return [];
      final raw = await _file.readAsString();
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ClaimModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveClaims(List<ClaimModel> claims) async {
    try {
      await _file.writeAsString(
        jsonEncode(claims.map((c) => c.toJson()).toList()),
      );
    } catch (_) {
      // Ignore storage errors so UI stays responsive.
    }
  }

  Future<List<ClaimModel>> addClaim(ClaimModel claim) async {
    final claims = await loadClaims();
    claims.add(claim);
    await saveClaims(claims);
    return claims;
  }

  Future<List<ClaimModel>> updateClaim(ClaimModel updated) async {
    final claims = await loadClaims();
    final idx = claims.indexWhere((c) => c.id == updated.id);
    if (idx >= 0) {
      claims[idx] = updated;
      await saveClaims(claims);
    }
    return claims;
  }

  Future<List<ClaimModel>> deleteClaim(String id) async {
    final claims = await loadClaims();
    claims.removeWhere((c) => c.id == id);
    await saveClaims(claims);
    return claims;
  }
}
