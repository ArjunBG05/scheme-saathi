// FILE: lib/fields.dart
// The questions the app can ask. The keys (age, gender, income, ...) are the same keys used by
// the SQL rules in Supabase, so do not rename them.

Map<String, String> l(String en, String hi, String mr) => {'en': en, 'hi': hi, 'mr': mr};

/// Picks the text for the chosen language, falling back to English.
String tr(Map<String, String> labels, String lang) => labels[lang] ?? labels['en'] ?? '';

class OptionDef {
  final String value;
  final Map<String, String> label;
  OptionDef(this.value, this.label);
}

class FieldDef {
  final String key;
  final String section; // basic | household | assets | special
  final bool isNumber;
  final Map<String, String> label;
  final List<OptionDef> options;
  final int min;
  final int max;

  FieldDef.number(this.key, this.section, this.label, {this.min = 0, this.max = 110})
      : isNumber = true,
        options = const [];

  FieldDef.select(this.key, this.section, this.label, this.options)
      : isNumber = false,
        min = 0,
        max = 0;

  FieldDef.yesNo(String key, String section, Map<String, String> label)
      : this.select(key, section, label, yesNoOptions);
}

final List<OptionDef> yesNoOptions = [
  OptionDef('yes', l('Yes', 'हाँ', 'होय')),
  OptionDef('no', l('No', 'नहीं', 'नाही')),
];

const List<String> kSections = ['basic', 'household', 'assets', 'special'];

final List<FieldDef> kFields = [
  // ---- About you ----
  FieldDef.number('age', 'basic', l('Age (years)', 'आयु (वर्ष)', 'वय (वर्षे)')),
  FieldDef.select('gender', 'basic', l('Gender', 'लिंग', 'लिंग'), [
    OptionDef('female', l('Female', 'महिला', 'महिला')),
    OptionDef('male', l('Male', 'पुरुष', 'पुरुष')),
    OptionDef('other', l('Other', 'अन्य', 'इतर')),
  ]),
  FieldDef.yesNo('in_maharashtra', 'basic', l('Lives in Maharashtra', 'महाराष्ट्र में रहते हैं', 'महाराष्ट्रात राहता')),
  FieldDef.number('years_in_maharashtra', 'basic',
      l('Years living in Maharashtra', 'महाराष्ट्र में कितने वर्षों से रह रहे हैं', 'महाराष्ट्रात किती वर्षांपासून राहता')),
  FieldDef.select('area', 'basic', l('Area', 'क्षेत्र', 'क्षेत्र'), [
    OptionDef('rural', l('Rural (village)', 'ग्रामीण (गाँव)', 'ग्रामीण (गाव)')),
    OptionDef('urban', l('Urban (town / city)', 'शहरी (कस्बा / शहर)', 'शहरी (शहर)')),
  ]),
  FieldDef.select('occupation', 'basic', l('Occupation', 'व्यवसाय', 'व्यवसाय'), [
    OptionDef('farmer', l('Farmer', 'किसान', 'शेतकरी')),
    OptionDef('worker', l('Worker / labourer', 'मज़दूर / कामगार', 'कामगार / मजूर')),
    OptionDef('student', l('Student', 'विद्यार्थी', 'विद्यार्थी')),
    OptionDef('homemaker', l('Homemaker', 'गृहिणी', 'गृहिणी')),
    OptionDef('self_employed', l('Self-employed / business', 'स्वरोज़गार / व्यवसाय', 'स्वयंरोजगार / व्यवसाय')),
    OptionDef('unemployed', l('Unemployed', 'बेरोज़गार', 'बेरोजगार')),
    OptionDef('other', l('Other', 'अन्य', 'इतर')),
  ]),
  FieldDef.select('category', 'basic', l('Social category', 'सामाजिक वर्ग', 'सामाजिक प्रवर्ग'), [
    OptionDef('SC', l('SC (incl. Nav-Buddha)', 'अनुसूचित जाति (नवबौद्ध सहित)', 'अनुसूचित जाती (नवबौद्धांसह)')),
    OptionDef('ST', l('ST', 'अनुसूचित जनजाति', 'अनुसूचित जमाती')),
    OptionDef('OBC', l('OBC', 'ओबीसी', 'ओबीसी')),
    OptionDef('General', l('General / other', 'सामान्य / अन्य', 'सर्वसाधारण / इतर')),
  ]),

  // ---- Household ----
  FieldDef.number('income', 'household',
      l('Annual family income (₹)', 'परिवार की वार्षिक आय (₹)', 'कुटुंबाचे वार्षिक उत्पन्न (₹)'),
      max: 100000000),
  FieldDef.yesNo('is_bpl', 'household',
      l('Below Poverty Line (BPL) household', 'गरीबी रेखा से नीचे (BPL) परिवार', 'दारिद्र्यरेषेखालील (BPL) कुटुंब')),
  FieldDef.select('ration_card', 'household', l('Ration card', 'राशन कार्ड', 'रेशन कार्ड'), [
    OptionDef('yellow', l('Yellow', 'पीला', 'पिवळे')),
    OptionDef('orange', l('Orange', 'केसरिया / नारंगी', 'केशरी')),
    OptionDef('antyodaya', l('Antyodaya', 'अंत्योदय', 'अंत्योदय')),
    OptionDef('white', l('White', 'सफ़ेद', 'पांढरे')),
    OptionDef('none', l('No ration card', 'राशन कार्ड नहीं', 'रेशन कार्ड नाही')),
  ]),
  FieldDef.yesNo('self_pays_income_tax', 'household',
      l('You pay income tax', 'आप आयकर देते हैं', 'तुम्ही आयकर भरता')),
  FieldDef.yesNo('family_pays_income_tax', 'household',
      l('Anyone in your family pays income tax', 'परिवार में कोई आयकर देता है', 'कुटुंबात कोणी आयकर भरते')),
  FieldDef.yesNo('govt_employee_family', 'household',
      l('A family member is a government employee or pensioner', 'परिवार में कोई सरकारी कर्मचारी या पेंशनभोगी है',
          'कुटुंबात कोणी सरकारी कर्मचारी किंवा निवृत्तिवेतनधारक आहे')),
  FieldDef.yesNo('has_four_wheeler', 'household',
      l('Family owns a four-wheeler (not a tractor)', 'परिवार के पास चारपहिया वाहन है (ट्रैक्टर नहीं)',
          'कुटुंबाकडे चारचाकी वाहन आहे (ट्रॅक्टर नाही)')),
  FieldDef.yesNo('has_lpg', 'household',
      l('Household already has an LPG connection', 'घर में पहले से LPG कनेक्शन है', 'घरात आधीच LPG कनेक्शन आहे')),

  // ---- Land, house and bank ----
  FieldDef.yesNo('owns_land', 'assets', l('Own agricultural land', 'खेती की ज़मीन के मालिक हैं', 'शेतजमिनीचे मालक आहात')),
  FieldDef.yesNo('has_pucca_house', 'assets', l('Own a pucca (permanent) house', 'पक्का मकान है', 'पक्के घर आहे')),
  FieldDef.yesNo('has_bank_account', 'assets',
      l('Have a bank or post office account', 'बैंक या डाकघर खाता है', 'बँक किंवा पोस्ट खाते आहे')),

  // ---- Special situations ----
  FieldDef.select('vulnerability', 'special', l('Special situation', 'विशेष स्थिति', 'विशेष परिस्थिती'), [
    OptionDef('none', l('None', 'कोई नहीं', 'काही नाही')),
    OptionDef('disability', l('Person with a disability', 'दिव्यांग व्यक्ति', 'दिव्यांग व्यक्ती')),
    OptionDef('critical_illness',
        l('Critical illness (TB, cancer, AIDS, leprosy)', 'गंभीर बीमारी (टीबी, कैंसर, एड्स, कुष्ठ)', 'गंभीर आजार (क्षयरोग, कर्करोग, एड्स, कुष्ठरोग)')),
    OptionDef('destitute_widow', l('Destitute widow', 'निराश्रित विधवा', 'निराधार विधवा')),
    OptionDef('destitute_divorced',
        l('Destitute divorced / abandoned woman', 'निराश्रित तलाकशुदा / परित्यक्ता महिला', 'निराधार घटस्फोटित / परित्यक्ता महिला')),
    OptionDef('orphan', l('Orphan', 'अनाथ', 'अनाथ')),
  ]),
  FieldDef.yesNo('girl_child_under_10', 'special',
      l('Have a girl child under 10 years', '10 वर्ष से कम उम्र की बेटी है', '१० वर्षांपेक्षा लहान मुलगी आहे')),
  FieldDef.yesNo('pregnant_or_new_mother', 'special',
      l('Pregnant or recently delivered', 'गर्भवती या हाल ही में प्रसव हुआ', 'गर्भवती किंवा नुकतीच प्रसूत')),
  FieldDef.yesNo('business_plan', 'special',
      l('Run or plan a small non-farm business', 'छोटा गैर-कृषि व्यवसाय चलाते हैं या शुरू करना चाहते हैं',
          'लहान बिगर-शेती व्यवसाय चालवता किंवा सुरू करायचा आहे')),
];

FieldDef? fieldByKey(String key) {
  for (final f in kFields) {
    if (f.key == key) return f;
  }
  return null;
}

/// Keeps only known fields with valid values. Used on everything the AI or the voice step returns,
/// so a wrong guess can never put an impossible value into the profile.
Map<String, dynamic> sanitizeProfile(Map<String, dynamic> raw) {
  final out = <String, dynamic>{};
  raw.forEach((key, value) {
    final f = fieldByKey(key);
    if (f == null || value == null) return;
    if (f.isNumber) {
      final n = value is num ? value : num.tryParse(value.toString());
      if (n != null && n >= f.min && n <= f.max) out[key] = n.round();
    } else {
      final s = value.toString();
      if (f.options.any((o) => o.value == s)) out[key] = s;
    }
  });
  return out;
}
