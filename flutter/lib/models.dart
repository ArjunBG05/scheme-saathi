// FILE: lib/models.dart

class RuleResult {
  final String field, op, required, result; // result: pass | fail | unknown
  final String? actual;
  final int grp;
  RuleResult({required this.field, required this.op, required this.required, required this.result, this.actual, required this.grp});

  factory RuleResult.fromJson(Map<String, dynamic> j) => RuleResult(
        field: '${j['field']}',
        op: '${j['op']}',
        required: '${j['required']}',
        result: '${j['result']}',
        actual: j['actual']?.toString(),
        grp: (j['grp'] as num?)?.toInt() ?? 0,
      );
}

class SchemeResult {
  final String id, name, level, category, benefit, status; // status: eligible | maybe | not_eligible
  final String? applyUrl, sourceUrl, verifiedNote, lastVerified;
  final List<RuleResult> rules;
  final List<String> documents, notes;

  SchemeResult({
    required this.id,
    required this.name,
    required this.level,
    required this.category,
    required this.benefit,
    required this.status,
    this.applyUrl,
    this.sourceUrl,
    this.verifiedNote,
    this.lastVerified,
    required this.rules,
    required this.documents,
    required this.notes,
  });

  factory SchemeResult.fromJson(Map<String, dynamic> j) => SchemeResult(
        id: '${j['id']}',
        name: '${j['name']}',
        level: '${j['level']}',
        category: '${j['category']}',
        benefit: '${j['benefit']}',
        status: '${j['status']}',
        applyUrl: j['apply_url']?.toString(),
        sourceUrl: j['source_url']?.toString(),
        verifiedNote: j['verified_note']?.toString(),
        lastVerified: j['last_verified']?.toString(),
        rules: ((j['rules'] as List?) ?? []).map((e) => RuleResult.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
        documents: ((j['documents'] as List?) ?? []).map((e) => '$e').toList(),
        notes: ((j['notes'] as List?) ?? []).map((e) => '$e').toList(),
      );
}
