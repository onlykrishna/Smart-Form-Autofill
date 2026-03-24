import 'package:get/get.dart';

import '../models/form_history_model.dart';
import 'database_service.dart';

class AutofillService extends GetxService {
  static AutofillService get to => Get.find();

  final DatabaseService _db = DatabaseService.to;

  final RxBool isEnabled = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final val = await _db.getSetting('autofill_enabled');
    isEnabled.value = val != 'false';
  }

  Future<void> setEnabled(bool value) async {
    isEnabled.value = value;
    await _db.setSetting('autofill_enabled', value.toString());
  }

  // ─── Suggestion Engine ──────────────────────────────────────────────────

  Future<List<SuggestionItem>> getSuggestions(
      String fieldName,
      String query, {
        int limit = 5,
      }) async {
    if (!isEnabled.value) return [];

    List<FormHistoryModel> raw;
    if (query.trim().isEmpty) {
      raw = await _db.getRecentSuggestions(fieldName, limit: limit);
    } else {
      raw = await _db.getFieldSuggestions(fieldName, query, limit: limit);
    }

    return raw
        .map((h) => SuggestionItem(
      value: h.fieldValue,
      usageCount: h.usageCount,
      lastUsed: h.lastUsed,
      matchScore: _computeMatchScore(h.fieldValue, query, h.usageCount),
    ))
        .toList()
      ..sort((a, b) => b.matchScore.compareTo(a.matchScore));
  }

  /// Iterative log base-2 — no extension, no recursion issues.
  double _log2(double x) {
    if (x <= 1) return 0;
    double result = 0;
    double val = x;
    while (val > 1) {
      val /= 2;
      result += 1;
    }
    return result;
  }

  /// Fuzzy match score: exact > prefix > substring > char-match + frequency bonus.
  double _computeMatchScore(String value, String query, int usageCount) {
    if (query.isEmpty) return usageCount.toDouble();

    final v = value.toLowerCase();
    final q = query.toLowerCase();

    double score = 0;

    if (v == q) {
      score += 100;
    } else if (v.startsWith(q)) {
      score += 80;
    } else if (v.contains(q)) {
      score += 50;
    }

    // Fuzzy character match bonus
    int matched = 0;
    int qi = 0;
    for (int i = 0; i < v.length && qi < q.length; i++) {
      if (v[i] == q[qi]) {
        matched++;
        qi++;
      }
    }
    score += (matched / q.length) * 20;

    // Frequency bonus (log scale)
    if (usageCount > 0) {
      final clamped = usageCount.clamp(1, 100).toDouble();
      score += _log2(clamped);
    }

    return score;
  }

  /// Record that a field value was used.
  Future<void> recordUsage(String fieldName, String value,
      {String fieldType = 'text'}) async {
    if (value.trim().isEmpty) return;
    final history = FormHistoryModel(
      fieldName: fieldName,
      fieldValue: value.trim(),
      fieldType: fieldType,
      lastUsed: DateTime.now(),
    );
    await _db.insertOrUpdateFormHistory(history);
  }

  /// Record all fields from a completed form save.
  Future<void> recordFormSave(Map<String, String> fieldValues) async {
    for (final entry in fieldValues.entries) {
      if (entry.value.trim().isNotEmpty) {
        await recordUsage(entry.key, entry.value);
      }
    }
  }

  // ─── Smart Field Helpers ────────────────────────────────────────────────

  static String formatPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    String local = digits;
    if (local.startsWith('91') && local.length > 10) {
      local = local.substring(2);
    }
    if (local.length > 5) {
      return '+91 ${local.substring(0, 5)} ${local.substring(5, local.length.clamp(0, 10))}';
    }
    if (local.isNotEmpty) return '+91 $local';
    return '';
  }

  static String formatDate(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 4) {
      return '${digits.substring(0, 2)}/${digits.substring(2, 4)}/${digits.substring(4, digits.length.clamp(0, 8))}';
    }
    if (digits.length > 2) {
      return '${digits.substring(0, 2)}/${digits.substring(2)}';
    }
    return digits;
  }

  static String smartCapitalize(String value) {
    if (value.isEmpty) return value;
    return value.split(' ').map((w) {
      if (w.isEmpty) return w;
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join(' ');
  }

  static String detectFieldType(String fieldName) {
    final f = fieldName.toLowerCase();
    if (f.contains('email')) return 'email';
    if (f.contains('phone') || f.contains('mobile')) return 'phone';
    if (f.contains('date') || f.contains('dob') || f.contains('birth')) return 'date';
    if (f.contains('postal') || f.contains('zip') || f.contains('pin')) return 'number';
    if (f.contains('url') || f.contains('website') || f.contains('link')) return 'url';
    return 'text';
  }

  static ({String firstName, String lastName}) splitFullName(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return (firstName: '', lastName: '');
    if (parts.length == 1) return (firstName: parts[0], lastName: '');
    return (firstName: parts.first, lastName: parts.sublist(1).join(' '));
  }
}

class SuggestionItem {
  final String value;
  final int usageCount;
  final DateTime lastUsed;
  final double matchScore;

  const SuggestionItem({
    required this.value,
    required this.usageCount,
    required this.lastUsed,
    required this.matchScore,
  });
}