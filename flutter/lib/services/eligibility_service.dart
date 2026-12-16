// FILE: lib/services/eligibility_service.dart
// Talks to Supabase: the SQL rule engine, the unmatched-request log, and the AI explanation.

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../models.dart';

class EligibilityService {
  SupabaseClient get _db => Supabase.instance.client;

  /// Runs check_eligibility() in the database. The AI is NOT involved here.
  Future<List<SchemeResult>> check(Map<String, dynamic> profile) async {
    final data = await _db.rpc('check_eligibility', params: {'p_profile': profile});
    final list = (data as List?) ?? [];
    return list.map((e) => SchemeResult.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  /// Feedback loop: store what people asked for that we could not match. No name, no ID, no phone.
   Future<bool> logGap({required String kind, String message = '', required String lang, required Map<String, dynamic> profile}) async {
    // Privacy: store only coarse, non-sensitive fields. No age, income or vulnerability.
    const allowed = ['gender', 'occupation', 'category', 'area'];
    final safe = {for (final k in allowed) if (profile.containsKey(k)) k: profile[k]};
    try {
      await _db.from('gap_log').insert({
        'kind': kind,
        'message': message.length > 500 ? message.substring(0, 500) : message,
        'lang': lang,
        'profile': safe,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Plain-language explanation of ONE result, using only facts the database already returned.
  Future<String?> explain(SchemeResult s, List<String> reasons, String lang) async {
    if (!AppConfig.isConfigured) return null;
    try {
      final res = await _db.functions
          .invoke(AppConfig.assistFunction, body: {
            'mode': 'explain',
            'lang': lang,
            'scheme': {
              'name': s.name,
              'level': s.level,
              'benefit': s.benefit,
              'status': s.status,
              'reasons': reasons,
              'documents': s.documents,
              'notes': s.notes,
            },
          })
          .timeout(const Duration(seconds: 20));
      final data = res.data;
      if (data is Map && data['text'] is String && (data['text'] as String).trim().isNotEmpty) {
        return (data['text'] as String).trim();
      }
    } catch (_) {}
    return null;
  }
}
