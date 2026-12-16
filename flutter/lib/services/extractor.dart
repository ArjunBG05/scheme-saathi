// FILE: lib/services/extractor.dart
// Turns the citizen's words into profile fields.
//  1) Tries the AI helper (Supabase Edge Function "smart-assist" -> Gemini).
//  2) If that fails or times out, uses a simple built-in reader so the demo never breaks.
// Either way the result is cleaned by sanitizeProfile() and the user CONFIRMS it before matching.

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../fields.dart';

class ExtractResult {
  final Map<String, dynamic> fields;
  final bool usedAi;
  ExtractResult(this.fields, this.usedAi);
}

Future<ExtractResult> extractProfile(String text, String lang) async {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return ExtractResult({}, false);

  if (AppConfig.isConfigured) {
    try {
      final res = await Supabase.instance.client.functions
          .invoke(AppConfig.assistFunction, body: {'mode': 'extract', 'lang': lang, 'text': trimmed})
          .timeout(const Duration(seconds: 15));
      final data = res.data;
      if (data is Map && data['fields'] is Map) {
        final clean = sanitizeProfile(Map<String, dynamic>.from(data['fields'] as Map));
        return ExtractResult(clean, true);
      }
    } catch (_) {
      // fall through to the local reader
    }
  }
  return ExtractResult(sanitizeProfile(localExtract(trimmed)), false);
}

// ---------------------------------------------------------------------------------------------
// Simple local reader (fallback). Same idea as the web prototype's extract.js.
// ---------------------------------------------------------------------------------------------

const _deva = '०१२३४५६७८९';

String _normalize(String t) {
  final b = StringBuffer();
  for (final r in t.runes) {
    final ch = String.fromCharCode(r);
    final i = _deva.indexOf(ch);
    b.write(i >= 0 ? '$i' : ch);
  }
  var s = b.toString();
  // "1,20,000" -> "120000"
  s = s.replaceAllMapped(RegExp(r'(\d),(?=\d)'), (m) => m[1]!);
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

RegExp _re(String p) => RegExp(p, caseSensitive: false, unicode: true);

final _female = _re(r'\b(woman|women|female|girl|lady|wife|mother|widow|she)\b|महिला|स्त्री|औरत|बाई|मुलगी|विधवा|गृहिणी');
final _male = _re(r'\b(man|male|boy|husband|father|he)\b|पुरुष|पुरूष|आदमी|माणूस|मुलगा');
final _farmer = _re(r'\b(farmer|farming|kisan|agricultur\w*)\b|शेतकरी|शेती|किसान|खेती');
final _student = _re(r'\b(student|college|studying)\b|विद्यार्थी|विद्यार्थिनी|छात्र|छात्रा');
final _homemaker = _re(r'\b(housewife|homemaker)\b|गृहिणी');
final _selfEmp = _re(r'\b(shop|business|vendor|self[- ]employed)\b|दुकान|व्यवसाय|धंदा|व्यापार');
final _worker = _re(r'\b(worker|labou?rer|mazdoor|daily wage)\b|मजूर|कामगार|मजदूर');
final _unemployed = _re(r'\b(unemployed|jobless)\b|बेरोजगार|बेकार');
final _sc = _re(r'\bSC\b|scheduled caste|दलित|अनुसूचित जाती|अनुसूचित जाति|नवबौद्ध');
final _st = _re(r'\bST\b|tribal|scheduled tribe|आदिवासी|अनुसूचित जमाती|अनुसूचित जनजाति');
final _obc = _re(r'\bOBC\b|ओबीसी');
final _bpl = _re(r'\bBPL\b|below poverty|गरीबी रेषे|गरीबी रेखा|दारिद्र्य');
final _yellow = _re(r'yellow (ration )?card|पिवळ\S*|पीला|पीले|पीली');
final _orange = _re(r'orange (ration )?card|केशरी|नारंगी');
final _white = _re(r'white (ration )?card|पांढऱ्या|पांढरे|सफेद|सफ़ेद');
final _antyodaya = _re(r'antyodaya|अंत्योदय');
final _rural = _re(r'\b(rural|village)\b|गाव|ग्रामीण|खेड');
final _urban = _re(r'\b(urban|city|town)\b|शहर|नगर');
final _maha = _re(r'maharashtra|mumbai|pune|nagpur|nashik|thane|aurangabad|solapur|kolhapur|महाराष्ट्र|मुंबई|पुणे|नागपूर|नाशिक|ठाणे');
final _pregnant = _re(r'\b(pregnant|expecting|newborn|new mother)\b|गर्भवती|गरोदर|प्रसूत');
final _disability = _re(r'\b(disabled|disability|divyang)\b|दिव्यांग|अपंग|विकलांग');
final _widow = _re(r'\bwidow\b|विधवा');
final _orphan = _re(r'\borphan\b|अनाथ');
final _illness = _re(r'\b(tuberculosis|cancer|leprosy|hiv|aids)\b|क्षयरोग|कर्करोग|कैंसर');
final _noLand = _re(r"\b(no land|landless|don'?t (have|own) (any )?land)\b|भूमिहीन|जमीन नाही|जमीन नहीं");
final _land = _re(r'\b\d+(\.\d+)? ?(acre|acres)\b|\b(own|have|owns)\b[^.]{0,20}\b(land|farm)\b|एकर|शेतजमीन|जमीन आहे|जमीन है');
final _noBank = _re(r"\b(no|don'?t have (a|any)) bank account\b|बँक खाते नाही|बैंक खाता नहीं");
final _bank = _re(r'bank account|savings account|बँक खाते|बँक अकाउंट|बैंक खाता');

int? _age(String t) {
  for (final p in [
    r'(\d{1,3})\s*(?:years?|yrs?|y/o|वर्षांची|वर्षांचा|वर्षाचा|वर्षाची|वर्षे|वर्ष|साल)',
    r'\b(?:age|aged|वय|उम्र)\s*(?:is|of|:)?\s*(\d{1,3})\b',
    r'\bi am (\d{1,3})\b',
  ]) {
    final m = _re(p).firstMatch(t);
    if (m != null) {
      final n = int.parse(m[1]!);
      if (n <= 110) return n;
    }
  }
  return null;
}

int? _income(String t) {
  const unit = r'(lakh|lac|lakhs|crore|thousand|k|लाख|हजार|करोड)?';
  const amount = r'(?:₹|rs\.?|inr|rupees)?\s*(\d+(?:\.\d+)?)\s*' + unit;
  const keyword = r'(?:income|earn\w*|salary|उत्पन्न|कमाई|आय|पगार|वेतन)';
  var m = _re(keyword + r'[^\d₹]{0,30}' + amount).firstMatch(t);
  m ??= _re(amount + r'[^.]{0,25}' + keyword).firstMatch(t);
  if (m == null) return null;
  final n = double.tryParse(m[1]!);
  if (n == null) return null;
  final u = (m[2] ?? '').toLowerCase();
  var v = n;
  if (RegExp('lakh|lac|लाख').hasMatch(u)) {
    v = n * 100000;
  } else if (RegExp('crore|करोड').hasMatch(u)) {
    v = n * 10000000;
  } else if (RegExp('thousand|हजार|^k\$').hasMatch(u)) {
    v = n * 1000;
  }
  final end = (m.end + 25) > t.length ? t.length : m.end + 25;
  final ctx = t.substring(m.start, end);
  if (_re(r'per month|monthly|a month|दरमहा|प्रति माह|महिना|महीना').hasMatch(ctx)) v *= 12;
  return v.round();
}

Map<String, dynamic> localExtract(String raw) {
  final t = _normalize(raw);
  final f = <String, dynamic>{};
  if (t.isEmpty) return f;

  final age = _age(t);
  if (age != null) f['age'] = age;

  final fe = _female.hasMatch(t), ma = _male.hasMatch(t);
  if (fe && !ma) {
    f['gender'] = 'female';
  } else if (ma && !fe) {
    f['gender'] = 'male';
  }

  final occ = <String>[
    if (_farmer.hasMatch(t)) 'farmer',
    if (_student.hasMatch(t)) 'student',
    if (_homemaker.hasMatch(t)) 'homemaker',
    if (_selfEmp.hasMatch(t)) 'self_employed',
    if (_worker.hasMatch(t)) 'worker',
    if (_unemployed.hasMatch(t)) 'unemployed',
  ];
  if (occ.length == 1) f['occupation'] = occ.first;

  if (_sc.hasMatch(t)) {
    f['category'] = 'SC';
  } else if (_st.hasMatch(t)) {
    f['category'] = 'ST';
  } else if (_obc.hasMatch(t)) {
    f['category'] = 'OBC';
  }

  final inc = _income(t);
  if (inc != null) f['income'] = inc;
  if (_bpl.hasMatch(t)) f['is_bpl'] = 'yes';

  if (_antyodaya.hasMatch(t)) {
    f['ration_card'] = 'antyodaya';
  } else if (_yellow.hasMatch(t)) {
    f['ration_card'] = 'yellow';
  } else if (_orange.hasMatch(t)) {
    f['ration_card'] = 'orange';
  } else if (_white.hasMatch(t)) {
    f['ration_card'] = 'white';
  }

  if (_rural.hasMatch(t) && !_urban.hasMatch(t)) {
    f['area'] = 'rural';
  } else if (_urban.hasMatch(t) && !_rural.hasMatch(t)) {
    f['area'] = 'urban';
  }
  if (_maha.hasMatch(t)) f['in_maharashtra'] = 'yes';

  if (_noLand.hasMatch(t)) {
    f['owns_land'] = 'no';
  } else if (_land.hasMatch(t)) {
    f['owns_land'] = 'yes';
  }
  if (_noBank.hasMatch(t)) {
    f['has_bank_account'] = 'no';
  } else if (_bank.hasMatch(t)) {
    f['has_bank_account'] = 'yes';
  }
  if (_pregnant.hasMatch(t)) {
    f['pregnant_or_new_mother'] = 'yes';
    f['gender'] ??= 'female';
  }
  if (_disability.hasMatch(t)) {
    f['vulnerability'] = 'disability';
  } else if (_illness.hasMatch(t)) {
    f['vulnerability'] = 'critical_illness';
  } else if (_widow.hasMatch(t)) {
    f['vulnerability'] = 'destitute_widow';
    f['gender'] ??= 'female';
  } else if (_orphan.hasMatch(t)) {
    f['vulnerability'] = 'orphan';
  }
  return f;
}
