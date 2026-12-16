// FILE: lib/strings.dart
// All screen text in English / Hindi / Marathi. Add a key here, then use S.t(lang, 'key').

class S {
  static String t(String lang, String key) => (_m[key]?[lang]) ?? (_m[key]?['en']) ?? key;

  static const Map<String, Map<String, String>> _m = {
    'title': {'en': 'Scheme Saathi', 'hi': 'योजना साथी', 'mr': 'योजना साथी'},
    'tagline': {
      'en': 'Tell us about yourself. We tell you which government schemes you may qualify for.',
      'hi': 'अपने बारे में बताइए। हम बताएँगे कि आप किन सरकारी योजनाओं के पात्र हो सकते हैं।',
      'mr': 'तुमच्याबद्दल सांगा. तुम्ही कोणत्या सरकारी योजनांसाठी पात्र असू शकता ते आम्ही सांगू.',
    },
    'say_it': {'en': 'Say or type it in your own words', 'hi': 'अपने शब्दों में बोलिए या लिखिए', 'mr': 'तुमच्या शब्दांत बोला किंवा लिहा'},
    'hint': {
      'en': 'Example: I am a 45 year old woman farmer in Maharashtra, 2 acres land, family income 1.2 lakh, yellow ration card.',
      'hi': 'उदाहरण: मैं 45 साल की महिला किसान हूँ, महाराष्ट्र में, 2 एकड़ ज़मीन, परिवार की आय 1.2 लाख, पीला राशन कार्ड।',
      'mr': 'उदाहरण: मी ४५ वर्षांची महिला शेतकरी आहे, महाराष्ट्रात, २ एकर जमीन, कुटुंबाचे उत्पन्न १.२ लाख, पिवळे रेशन कार्ड.',
    },
    'mic': {'en': 'Speak', 'hi': 'बोलिए', 'mr': 'बोला'},
    'listening': {'en': 'Listening… tap to stop', 'hi': 'सुन रहे हैं… रोकने के लिए दबाएँ', 'mr': 'ऐकत आहे… थांबवण्यासाठी दाबा'},
    'mic_unavailable': {
      'en': 'Voice input is not available on this device. Please type instead.',
      'hi': 'इस डिवाइस पर आवाज़ से इनपुट उपलब्ध नहीं है। कृपया लिखिए।',
      'mr': 'या उपकरणावर आवाजाने माहिती देता येत नाही. कृपया लिहा.',
    },
    'understand': {'en': 'Understand my details', 'hi': 'मेरी जानकारी समझें', 'mr': 'माझी माहिती समजून घ्या'},
    'confirm_title': {
      'en': 'Check your details (you can change anything)',
      'hi': 'अपनी जानकारी जाँचें (आप कुछ भी बदल सकते हैं)',
      'mr': 'तुमची माहिती तपासा (काहीही बदलू शकता)',
    },
    'filled_n': {'en': 'filled from your words', 'hi': 'आपके शब्दों से भरे गए', 'mr': 'तुमच्या शब्दांतून भरले'},
    'nothing_found': {
      'en': 'We could not find details in that text. Please fill the form below.',
      'hi': 'इस पाठ में जानकारी नहीं मिली। कृपया नीचे फ़ॉर्म भरें।',
      'mr': 'या मजकुरात माहिती सापडली नाही. कृपया खालील फॉर्म भरा.',
    },
    'used_offline': {
      'en': 'The AI helper was not reachable, so a simple reader was used. Please check every field.',
      'hi': 'AI सहायक उपलब्ध नहीं था, इसलिए साधारण रीडर इस्तेमाल हुआ। कृपया हर जानकारी जाँचें।',
      'mr': 'AI सहाय्यक उपलब्ध नव्हता, म्हणून साधा वाचक वापरला. कृपया प्रत्येक माहिती तपासा.',
    },
    'skip': {'en': '— skip / not sure —', 'hi': '— छोड़ें / पता नहीं —', 'mr': '— वगळा / माहीत नाही —'},
    'find': {'en': 'Find my schemes', 'hi': 'मेरी योजनाएँ खोजें', 'mr': 'माझ्या योजना शोधा'},
    'sec_basic': {'en': 'About you', 'hi': 'आपके बारे में', 'mr': 'तुमच्याबद्दल'},
    'sec_household': {'en': 'Household', 'hi': 'परिवार', 'mr': 'कुटुंब'},
    'sec_assets': {'en': 'Land, house and bank', 'hi': 'ज़मीन, मकान और बैंक', 'mr': 'जमीन, घर आणि बँक'},
    'sec_special': {'en': 'Special situations', 'hi': 'विशेष स्थितियाँ', 'mr': 'विशेष परिस्थिती'},
    'privacy': {
      'en': 'We never ask for Aadhaar, phone number or name. Only the answers above are used to check schemes. Guidance only, not a final decision: rules and amounts change, so confirm at the official portal or office before you apply.',
      'hi': 'हम आधार, फ़ोन नंबर या नाम नहीं माँगते। योजनाएँ जाँचने के लिए केवल ऊपर के उत्तर इस्तेमाल होते हैं। यह केवल मार्गदर्शन है, अंतिम निर्णय नहीं: नियम और राशि बदलते हैं, इसलिए आवेदन से पहले आधिकारिक पोर्टल या कार्यालय में पुष्टि करें।',
      'mr': 'आम्ही आधार, फोन नंबर किंवा नाव मागत नाही. योजना तपासण्यासाठी फक्त वरील उत्तरे वापरली जातात. हे फक्त मार्गदर्शन आहे, अंतिम निर्णय नाही: नियम आणि रक्कम बदलतात, म्हणून अर्ज करण्यापूर्वी अधिकृत पोर्टल किंवा कार्यालयात खात्री करा.',
    },
    'setup_needed': {
      'en': 'Setup needed: paste your Supabase URL and key in lib/config.dart (see GUIDE.md).',
      'hi': 'सेटअप ज़रूरी: lib/config.dart में Supabase URL और key डालें (GUIDE.md देखें)।',
      'mr': 'सेटअप आवश्यक: lib/config.dart मध्ये Supabase URL आणि key टाका (GUIDE.md पहा).',
    },
    'results': {'en': 'Your results', 'hi': 'आपके नतीजे', 'mr': 'तुमचे निकाल'},
    'back': {'en': 'Change my answers', 'hi': 'मेरे उत्तर बदलें', 'mr': 'माझी उत्तरे बदला'},
    'g_eligible': {'en': 'You likely qualify', 'hi': 'आप संभवतः पात्र हैं', 'mr': 'तुम्ही बहुधा पात्र आहात'},
    'g_maybe': {'en': 'Maybe — need more information', 'hi': 'शायद — और जानकारी चाहिए', 'mr': 'कदाचित — अधिक माहिती हवी'},
    'g_not': {'en': 'Not matched', 'hi': 'मेल नहीं खाता', 'mr': 'जुळत नाही'},
    'loading': {'en': 'Checking schemes…', 'hi': 'योजनाएँ जाँच रहे हैं…', 'mr': 'योजना तपासत आहे…'},
    'error_net': {
      'en': 'Could not reach the server. Check your internet and the Supabase settings, then try again.',
      'hi': 'सर्वर से संपर्क नहीं हो सका। इंटरनेट और Supabase सेटिंग जाँचें, फिर कोशिश करें।',
      'mr': 'सर्व्हरशी संपर्क होऊ शकला नाही. इंटरनेट आणि Supabase सेटिंग तपासा, मग पुन्हा प्रयत्न करा.',
    },
    'benefit': {'en': 'Benefit', 'hi': 'लाभ', 'mr': 'लाभ'},
    'why': {'en': 'Why', 'hi': 'कारण', 'mr': 'कारण'},
    'you': {'en': 'you', 'hi': 'आप', 'mr': 'तुम्ही'},
    'docs': {'en': 'Documents to carry (tap to tick)', 'hi': 'साथ ले जाने वाले दस्तावेज़ (टिक करें)', 'mr': 'सोबत न्यायची कागदपत्रे (टिक करा)'},
    'also_check': {'en': 'Also check', 'hi': 'यह भी जाँचें', 'mr': 'हे देखील तपासा'},
    'explain': {'en': 'Explain in simple words', 'hi': 'आसान शब्दों में समझाएँ', 'mr': 'सोप्या शब्दांत समजवा'},
    'explain_fail': {
      'en': 'The AI helper is not available right now. The reasons above are still correct.',
      'hi': 'AI सहायक अभी उपलब्ध नहीं है। ऊपर दिए कारण फिर भी सही हैं।',
      'mr': 'AI सहाय्यक आत्ता उपलब्ध नाही. वरील कारणे तरीही बरोबर आहेत.',
    },
    'apply': {'en': 'Official page / apply', 'hi': 'आधिकारिक पेज / आवेदन', 'mr': 'अधिकृत पान / अर्ज'},
    'source': {'en': 'Source', 'hi': 'स्रोत', 'mr': 'स्रोत'},
    'verified': {'en': 'Last verified', 'hi': 'अंतिम बार जाँचा गया', 'mr': 'शेवटची पडताळणी'},
    'gap_title': {
      'en': 'Did not find what you need?',
      'hi': 'जो चाहिए वह नहीं मिला?',
      'mr': 'हवे ते सापडले नाही?',
    },
    'gap_body': {
      'en': 'Tell us which scheme or help you were looking for. We use this to add new schemes. Please do not write your name or phone number.',
      'hi': 'बताइए आप कौन सी योजना या मदद ढूँढ रहे थे। हम इससे नई योजनाएँ जोड़ते हैं। कृपया नाम या फ़ोन नंबर न लिखें।',
      'mr': 'तुम्ही कोणती योजना किंवा मदत शोधत होता ते सांगा. यातून आम्ही नवीन योजना जोडतो. कृपया नाव किंवा फोन नंबर लिहू नका.',
    },
    'gap_send': {'en': 'Send', 'hi': 'भेजें', 'mr': 'पाठवा'},
    'gap_thanks': {'en': 'Thank you. We will use this to improve.', 'hi': 'धन्यवाद। हम इससे सुधार करेंगे।', 'mr': 'धन्यवाद. आम्ही यातून सुधारणा करू.'},
    'gap_logged_auto': {
      'en': 'No scheme matched. Your answers (no name, no ID) were logged anonymously so we can add schemes.',
      'hi': 'कोई योजना मेल नहीं खाई। नई योजनाएँ जोड़ने के लिए आपके उत्तर (बिना नाम/ID) गुमनाम रूप से दर्ज हुए।',
      'mr': 'कोणतीही योजना जुळली नाही. नवीन योजना जोडण्यासाठी तुमची उत्तरे (नाव/ओळखपत्राशिवाय) अनामिकपणे नोंदवली.',
    },
    'rule_pass': {'en': 'matches', 'hi': 'मेल खाता है', 'mr': 'जुळते'},
    'rule_fail': {'en': 'does not match', 'hi': 'मेल नहीं खाता', 'mr': 'जुळत नाही'},
    'rule_unknown': {'en': 'we need this from you', 'hi': 'यह जानकारी चाहिए', 'mr': 'ही माहिती हवी'},
  };
}
