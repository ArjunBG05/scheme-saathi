// FILE: lib/utils.dart
import 'fields.dart';

/// 120000 -> "1,20,000" (Indian digit grouping, no intl package needed).
String indianNumber(String digits) {
  final n = num.tryParse(digits);
  if (n == null) return digits;
  var s = n.round().abs().toString();
  if (s.length <= 3) return n < 0 ? '-$s' : s;
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${n < 0 ? '-' : ''}${parts.join(',')},$last3';
}

/// Shows a stored value in the user's language (e.g. "yellow" -> "पिवळे").
String valueLabel(FieldDef f, String value, String lang) {
  if (f.isNumber) return f.key == 'income' ? '₹${indianNumber(value)}' : value;
  for (final o in f.options) {
    if (o.value == value) return tr(o.label, lang);
  }
  return value;
}

const _ops = {
  '>=': {'en': 'at least {v}', 'hi': 'कम से कम {v}', 'mr': 'किमान {v}'},
  '<=': {'en': 'at most {v}', 'hi': 'अधिकतम {v}', 'mr': 'जास्तीत जास्त {v}'},
  '=': {'en': '{v}', 'hi': '{v}', 'mr': '{v}'},
  'IN': {'en': 'one of: {v}', 'hi': 'इनमें से एक: {v}', 'mr': 'यापैकी एक: {v}'},
};

/// "Age: at least 21" in the chosen language.
String ruleSentence(String field, String op, String required, String lang) {
  final f = fieldByKey(field);
  if (f == null) return '$field $op $required';
  final v = op == 'IN'
      ? required.split(',').map((x) => valueLabel(f, x.trim(), lang)).join(', ')
      : valueLabel(f, required, lang);
  final template = _ops[op]?[lang] ?? _ops[op]?['en'] ?? '{v}';
  return '${tr(f.label, lang)}: ${template.replaceAll('{v}', v)}';
}
