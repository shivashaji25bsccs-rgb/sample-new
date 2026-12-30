import 'dart:convert';
import 'dart:io';
import '../models/saved_policy_model.dart';

/// Persists bookmarked plan IDs and saved pet-plan associations locally.
class SavedPlanStorageService {
  const SavedPlanStorageService();

  File get _file => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}pawcover_saved_plans.json');

  Future<Map<String, dynamic>> _readRoot() async {
    try {
      if (!await _file.exists()) {
        return {'bookmarks': <String>[], 'policies': <dynamic>[]};
      }
      final raw = await _file.readAsString();
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {'bookmarks': <String>[], 'policies': <dynamic>[]};
    }
  }

  Future<void> _writeRoot(Map<String, dynamic> data) async {
    try {
      await _file.writeAsString(jsonEncode(data));
    } catch (_) {
      // Ignore storage errors so UI remains responsive.
    }
  }

  Future<List<String>> loadBookmarks() async {
    final root = await _readRoot();
    final list = root['bookmarks'] as List<dynamic>? ?? [];
    return list.cast<String>().toList();
  }

  Future<List<String>> toggleBookmark(String planId) async {
    final root = await _readRoot();
    final bookmarks = (root['bookmarks'] as List<dynamic>? ?? [])
        .cast<String>()
        .toList();
    if (bookmarks.contains(planId)) {
      bookmarks.remove(planId);
    } else {
      bookmarks.add(planId);
    }
    root['bookmarks'] = bookmarks;
    await _writeRoot(root);
    return bookmarks;
  }

  Future<List<SavedPolicyModel>> loadPolicies() async {
    final root = await _readRoot();
    final list = root['policies'] as List<dynamic>? ?? [];
    return list
        .map((e) => SavedPolicyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<SavedPolicyModel>> savePolicy(SavedPolicyModel policy) async {
    final root = await _readRoot();
    final policies = (root['policies'] as List<dynamic>? ?? [])
        .map((e) => SavedPolicyModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final idx = policies.indexWhere((p) => p.id == policy.id);
    if (idx >= 0) {
      policies[idx] = policy;
    } else {
      policies.add(policy);
    }
    root['policies'] = policies.map((p) => p.toJson()).toList();
    await _writeRoot(root);
    return policies;
  }

  Future<List<SavedPolicyModel>> removePolicy(String id) async {
    final root = await _readRoot();
    final policies = (root['policies'] as List<dynamic>? ?? [])
        .map((e) => SavedPolicyModel.fromJson(e as Map<String, dynamic>))
        .where((p) => p.id != id)
        .toList();
    root['policies'] = policies.map((p) => p.toJson()).toList();
    await _writeRoot(root);
    return policies;
  }
}
