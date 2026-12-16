# Scheme Saathi (योजना साथी)

A Marathi-first mobile app that tells people in Maharashtra which government schemes they may qualify for, why, which documents to carry, and where to apply.

Built for the **Adaptics Open Innovation Hackathon** (Makers Need More x Adaption) by Arjun B. G. (solo).

- **Android app (APK):** [<link to the GitHub Release>](https://github.com/ArjunBG05/scheme-saathi/releases/tag/v1.1)
- **Live web demo:** <your deployed URL>
- **Demo video:** <LinkedIn / YouTube link>

## The problem

Government schemes exist, but many eligible people never apply. The rules are scattered across portals, written in difficult language, and mostly in English. People do not know which schemes apply to them or what papers to bring.

## What it does

1. The user **speaks or types** in Marathi, Hindi or English, for example: "I am a 45 year old woman farmer in Maharashtra, 2 acres of land, family income 1.2 lakh, yellow ration card."
2. An AI model **extracts a profile** (age, gender, occupation, income, ration card and so on).
3. The user **reviews and corrects** the profile in an editable form. Nothing is matched until they confirm.
4. A **SQL rule engine in the database** checks 18 Central and Maharashtra schemes and returns *likely eligible*, *maybe (more information needed)* or *not matched*.
5. Each scheme shows **why** (every rule with a tick, cross or question mark and the user's own value), a **tick-list of documents**, "also check" notes, the **official link**, the source and the **last verified date**.
6. "Explain in simple words" gives a short plain-language explanation in the user's language.
7. If nothing matches, or the user says a scheme is missing, a **feedback loop** logs the request anonymously so new schemes can be added.

**Design principle: AI understands, rules decide.** The AI only fills in the profile and explains results. Eligibility is decided only by SQL rules in the database, so the AI cannot invent an eligibility decision.

## Architecture

```
Flutter app (Android / web)
   |  voice (speech_to_text) or text
   |  profile extraction / explanation
   v
Supabase Edge Function "smart-assist"  --->  Google Gemini API
   (the Gemini key is stored only here, as a server secret)

Flutter app --->  Supabase PostgreSQL
                    schemes, rules, documents, notes, gap_log
                    check_eligibility(profile jsonb)   <- the rule engine
```

| Part | Technology |
|---|---|
| App | Flutter / Dart, Material 3 |
| Database and rule engine | Supabase (PostgreSQL), SQL function `check_eligibility` |
| AI | Google Gemini via a Supabase Edge Function (Deno / TypeScript) |
| Voice | `speech_to_text` (the phone's own speech recognizer) |
| Links | `url_launcher` |

If the AI service is unreachable, the app falls back to a simple built-in text reader so the form can still be filled by hand; eligibility checking is unaffected.

## Privacy and safety

- No Aadhaar number, name, phone number or address is asked for or stored.
- Only the answers on the form are sent to check schemes.
- The anonymous feedback log stores only coarse fields (gender, occupation, category, area), the language, and the optional message the user types. It does not store age, income or health or vulnerability information.
- The Gemini API key is never in the app or in this repository. It is a Supabase secret.
- The Supabase publishable (anon) key in the app is public by design. Row Level Security allows read-only access to scheme data and insert-only access to the feedback log.
- The app always tells users that results are guidance, not a final decision, and to confirm on the official portal.

## Repository layout

```
flutter/              Flutter app (lib/, android/, web/)
supabase/
  01_schema.sql       tables and Row Level Security
  02_eligibility.sql  check_eligibility() rule engine
  03_seed.sql         18 schemes (generated from data/schemes.json)
  04_tests.sql        13 SQL test cases for the rules
  edge-function/smart-assist/index.ts   Gemini extraction and explanation
data/schemes.json     scheme data with sources and verification notes
tools/make_seed.mjs   regenerates 03_seed.sql from schemes.json
.github/workflows/    builds the Android APK in GitHub Actions
```

## Schemes covered (18)

PM-KISAN, Ayushman Bharat PM-JAY, PM Ujjwala Yojana, Atal Pension Yojana, PMAY-Gramin, Sukanya Samriddhi Yojana, Majhi Ladki Bahin Yojana, MJPJAY, Shravan Bal Pension, Sanjay Gandhi Niradhar, Rajarshi Chhatrapati Shahu Maharaj EBC Scholarship, Ramai Awas, PMJJBY, PMSBY, IGNOAPS, PMMVY, Post-Matric Scholarship for SC Students, PM MUDRA.

## Run it yourself

You need Flutter, a free Supabase project and a free Google AI Studio key.

1. **Supabase:** in the SQL Editor run `supabase/01_schema.sql`, `02_eligibility.sql`, `03_seed.sql`, then `04_tests.sql` (it should report that all test cases passed).
2. **Edge Function:** in Supabase, create a function named `smart-assist` with the code from `supabase/edge-function/smart-assist/index.ts`. Turn off "Verify JWT". Add secrets `GEMINI_API_KEY` and, if the default model is unavailable, `GEMINI_MODEL` (we used `gemini-3.5-flash-lite`).
3. **App config:** put your Supabase URL and publishable key in `flutter/lib/config.dart`, or pass them with `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
4. **Run:**
   ```
   cd flutter
   flutter pub get
   flutter run -d chrome     # or a connected Android phone
   flutter build apk --release
   ```
   The release APK is also built automatically by GitHub Actions (`.github/workflows/apk.yml`).

## Testing

- `supabase/04_tests.sql`: 13 assertions covering eligible, ineligible and "need more information" cases, OR-groups (for example Shravan Bal Pension: BPL **or** income up to Rs 21,000), income limits and an empty profile.
- AI extraction was checked on the same sample profile in Marathi, Hindi and English, with matching results. These are sample tests, not a guarantee for every possible sentence.

## Limitations (honest notes)

- **18 schemes only.** It is a prototype, not a full catalogue of Maharashtra schemes.
- **Scheme data was compiled from official sources on 15 December 2026.** Some official portals could not be fetched, so each scheme carries a "verified note". Rules and amounts change; always confirm at the official portal or office before applying.
- Rules are simplified versions of the official conditions. "Maybe" is shown whenever information is missing instead of rejecting the user.
- Voice recognition uses the phone's built-in recognizer, so Marathi and Hindi quality depends on the device and installed voice packs.
- The AI can misread a sentence, which is why the user confirms the profile before matching.
- The Edge Function has no user login, so it could be called by anyone who knows its URL. This is acceptable for a prototype; a production version would add authentication and rate limiting.
- Scheme names and benefits are shown in English; the interface and explanations are in three languages.

## Roadmap

Office and helpline details per district, more schemes and districts, offline mode, WhatsApp access, and a reviewer dashboard for the feedback log.

## Author

Arjun B. G., VIT, Maharashtra. Built with AI-assisted development for the Adaptics Open Innovation Hackathon.
