import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppHistoryEntry {
  final String kind;
  final String title;
  final DateTime createdAt;
  final String? targetType;
  final String? targetId;

  const AppHistoryEntry({
    required this.kind,
    required this.title,
    required this.createdAt,
    this.targetType,
    this.targetId,
  });

  factory AppHistoryEntry.fromJson(Map<String, dynamic> json) {
    return AppHistoryEntry(
      kind: json['kind'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      targetType: json['target_type'] as String?,
      targetId: json['target_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'title': title,
    'created_at': createdAt.toIso8601String(),
    'target_type': targetType,
    'target_id': targetId,
  };
}

class AppHistoryService {
  AppHistoryService._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const int _maxEntries = 100;

  static String get _storageKey {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? 'guest';
    return 'app_history_$userId';
  }

  static Future<List<AppHistoryEntry>> getEntries() async {
    final raw = await _storage.read(key: _storageKey);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Invalid app history data.');
    }

    return decoded
        .map(
          (entry) =>
              AppHistoryEntry.fromJson(Map<String, dynamic>.from(entry as Map)),
        )
        .toList();
  }

  static Future<void> recordSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    await _record(
      AppHistoryEntry(
        kind: 'search',
        title: trimmed,
        createdAt: DateTime.now(),
      ),
    );
  }

  static Future<void> recordVisit({
    required String targetType,
    required String targetId,
    required String title,
  }) async {
    await _record(
      AppHistoryEntry(
        kind: 'visit',
        title: title,
        createdAt: DateTime.now(),
        targetType: targetType,
        targetId: targetId,
      ),
    );
  }

  static Future<void> _record(AppHistoryEntry entry) async {
    final entries = await getEntries();
    entries.removeWhere((existing) {
      if (entry.kind == 'search') {
        return existing.kind == 'search' &&
            existing.title.toLowerCase() == entry.title.toLowerCase();
      }
      return existing.kind == 'visit' &&
          existing.targetType == entry.targetType &&
          existing.targetId == entry.targetId;
    });
    entries.insert(0, entry);
    if (entries.length > _maxEntries) {
      entries.removeRange(_maxEntries, entries.length);
    }

    await _storage.write(
      key: _storageKey,
      value: jsonEncode(entries.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> clear() => _storage.delete(key: _storageKey);
}
