# Scheme Saathi: build guide (Flutter + Supabase + Gemini)

You build it yourself by copying the files in this kit. Nothing here has been compiled on a phone by me:
the **SQL and the Edge Function were tested**, the **Dart code was NOT** (no Flutter SDK in my sandbox).
So Step 9 is: run `flutter analyze`, and if anything is red, paste the exact error to me and I will fix it.

This guide assumes **Windows 10/11**. On macOS/Linux, tell me and I'll adjust the install steps.

---

## What you are building (matches your slides)

| Slide promise | Where it lives in this kit |
|---|---|
| Flutter app, Marathi / Hindi / English | `flutter/lib/**` |
| Voice input (Marathi/Hindi) | `speech_to_text` package, `home_screen.dart` (uses the phone's speech recognizer) |
| AI understands your words -> profile | Edge Function `smart-assist` (mode `extract`) calling Gemini; local fallback in `extractor.dart` |
| User confirms the profile | the editable form on the home screen |
| Supabase (PostgreSQL) tables + rule engine | `supabase/01_schema.sql`, `02_eligibility.sql`, `03_seed.sql` |
| Reasons, documents, apply link, source, last verified | `scheme_card.dart` |
| Plain-language explanation | "Explain in simple words" button (Edge Function mode `explain`) |
| Feedback loop for unmatched requests | `gap_log` table + the box at the bottom of results |
| Privacy: no Aadhaar, minimal data, key not in app | no such fields; Gemini key only in Supabase secrets |

Principle to say in your demo: **"AI understands, rules decide."** Eligibility comes only from SQL rules.

---

## Step 1. Install the tools (about 1 hour, mostly downloads)

1. **Flutter SDK**: follow https://docs.flutter.dev/get-started/install/windows . Unzip to `C:\src\flutter` (not in Program Files) and add `C:\src\flutter\bin` to your PATH.
2. **Git**: https://git-scm.com/download/win
3. **Android Studio**: https://developer.android.com/studio . Open it once, install the Android SDK, then in *More Actions -> SDK Manager -> SDK Tools* tick **Android SDK Command-line Tools**.
4. **VS Code** (recommended editor) with extensions **Flutter** and **Dart**.
5. **Google Chrome** (to run the web version).
6. Optional but best for the demo video: an **Android phone** with *Developer options -> USB debugging* on.
7. Open a new terminal and run `flutter doctor`. Follow what it says until Flutter, Android toolchain, Chrome and VS Code are ticked. Run `flutter doctor --android-licenses` and accept all.

Accounts (all free): **Supabase** (supabase.com), **Google AI Studio** (aistudio.google.com), **GitHub**.

---

## Step 2. Create the Supabase project and the database

1. supabase.com -> New project (any name, e.g. `scheme-saathi`, pick the nearest region, save the DB password).
2. Left menu **SQL Editor** -> New query. For each file **in this order**, paste the whole file and press **Run**:
   1. `supabase/01_schema.sql`
   2. `supabase/02_eligibility.sql`
   3. `supabase/03_seed.sql`  (18 schemes)
   4. `supabase/04_tests.sql`  (self-check; the message should say **All 13 test cases passed**)
3. Check: *Table Editor* shows `schemes` (18 rows), `rules`, `documents`, `notes`, `gap_log`.
4. **Project Settings -> API** (or *API Keys*): copy the **Project URL** and the **anon / publishable** key. Keep this tab open.

To change scheme data later: edit `data/schemes.json`, run `node tools/make_seed.mjs` (needs Node.js), paste the new `03_seed.sql` again.

---

## Step 3. Get a Gemini API key

1. aistudio.google.com -> **Get API key** -> create key. Copy it. **Never put it in the app or on GitHub.**

---

## Step 4. Deploy the AI helper (Edge Function)

1. Supabase dashboard -> **Edge Functions** -> **Deploy a new function** -> **Via Editor**.
2. Name it exactly `smart-assist`. Delete the sample code and paste the whole of `supabase/edge-function/smart-assist/index.ts`. Deploy.
3. Open the function's settings and turn **OFF "Verify JWT"** (new publishable keys are not JWTs, so this switch would block your app). Save/redeploy.
4. **Edge Functions -> Secrets** (or *Manage secrets*): add `GEMINI_API_KEY` = your key.
   Optional: `GEMINI_MODEL`. Default is `gemini-2.5-flash-lite`. If the function says *model not found*, open AI Studio, copy the name of a current Flash model, and set it here.
5. Honest limitation for your README: with JWT verification off, anyone who knows the function URL can call it. Fine for a hackathon prototype; production would add rate limiting / auth.

If Edge Functions give you trouble on demo day, the app still works: it falls back to the built-in reader and the SQL results are unaffected.

---

## Step 5. Create the Flutter project and place the files

In a terminal:

```
cd C:\Users\<you>\Documents
flutter create --org in.schemesaathi scheme_saathi
cd scheme_saathi
```

Now copy files from this kit's `flutter/` folder into that project:

| Kit file | Put it at | Action |
|---|---|---|
| `flutter/pubspec.yaml` | `scheme_saathi/pubspec.yaml` | **replace** |
| `flutter/lib/main.dart` | `scheme_saathi/lib/main.dart` | **replace** |
| `flutter/lib/config.dart`, `fields.dart`, `strings.dart`, `models.dart`, `utils.dart` | `scheme_saathi/lib/` | add |
| `flutter/lib/services/*.dart` | `scheme_saathi/lib/services/` | add (create folder) |
| `flutter/lib/screens/*.dart` | `scheme_saathi/lib/screens/` | add (create folder) |
| `flutter/lib/widgets/scheme_card.dart` | `scheme_saathi/lib/widgets/` | add (create folder) |
| `flutter/.github/workflows/pages.yml` | `scheme_saathi/.github/workflows/pages.yml` | add (create folders) |
| `flutter/android_snippets/AndroidManifest_PATCH.xml` | **do not copy**; open it and follow its two instructions inside `scheme_saathi/android/app/src/main/AndroidManifest.xml` | edit |

Delete the auto-made `test/widget_test.dart` (it refers to the old sample app).

**Paste your Supabase values** into `lib/config.dart` (replace the two `PASTE_...` texts). The anon/publishable key is meant to be public.

If the Android build complains about `minSdk`, open `android/app/build.gradle(.kts)` and set `minSdk = 24`.

---

## Step 6. Run it

```
flutter pub get
flutter analyze
flutter run -d chrome        # quickest check
flutter run                  # on a connected phone / emulator
```

**Test sentence** (type it, press *Understand my details*, check the form, press *Find my schemes*):

> I am a 45 year old woman farmer from Maharashtra with 2 acres of land. Family income is 1.2 lakh per year. I have a bank account and a yellow ration card.

Expected: PM-KISAN, Ladki Bahin, MJPJAY, PMJJBY etc. under "likely qualify / maybe"; Atal Pension Yojana under "Not matched" (age 45 is over its limit). Try the Marathi sentence from the hint too.

Also test: the mic button (Android: allow microphone; Marathi recognition needs Google's Marathi voice pack: *Settings -> Google -> Voice / Speech*), the checklist ticks, "Explain in simple words", and a profile that matches nothing (e.g. only a male, age 30, high income) which should show the "logged anonymously" note. Check *Supabase -> Table Editor -> gap_log* for the new row.

---

## Step 7. Build the phone app (APK) for the video

```
flutter build apk --release
```
File: `build\app\outputs\flutter-apk\app-release.apk`. Install on your phone and record the demo on it.

---

## Step 8. GitHub repo, deployed URL, LinkedIn

**Repo** (create an empty repo `scheme-saathi` on github.com first, no README):

```
cd C:\Users\<you>\Documents\scheme_saathi
git init
git add .
git commit -m "Scheme Saathi prototype"
git branch -M main
git remote add origin https://github.com/<your-username>/scheme-saathi.git
git push -u origin main
```
Also copy `supabase/`, `data/`, `tools/` and this `GUIDE.md` (as README content) into the repo before committing, so judges see the database and the AI function. Do not commit any API keys.

**Deployed URL** (Flutter web on GitHub Pages):
1. Repo -> Settings -> Pages -> Source: **GitHub Actions**.
2. Settings -> Secrets and variables -> Actions -> New secret: `SUPABASE_URL`, `SUPABASE_ANON_KEY`.
3. Push (or Actions -> *Deploy web to GitHub Pages* -> Run). Your URL: `https://<your-username>.github.io/scheme-saathi/`.
4. Open it and run the test sentence once. Voice on web works in Chrome only.

**LinkedIn post**: in the editor type `@` followed by "Makers Need More" and **pick the page from the suggestion list** (typing alone does not create a real tag; I don't know the page's exact name). Include the repo link, the live link, the video, and the hackathon hashtag. Draft:

> Built **Scheme Saathi** for the Adaptics Open Innovation Hackathon by @Makers Need More x Adaption.
>
> Millions of eligible people miss government schemes because the rules are scattered and hard to read. Scheme Saathi lets you speak or type in Marathi, Hindi or English, confirms your details, then checks 18 Central and Maharashtra schemes with SQL rules and shows why you match, which documents to carry, and the official link.
>
> AI understands. Rules decide. If nothing matches, the request is logged anonymously so we know which scheme to add next.
>
> Flutter + Supabase (PostgreSQL) + Gemini. No Aadhaar, no names.
> Live: <your link>  |  Code: <your repo>
> #Adaptics #OpenInnovation #Flutter #Supabase #GovTech

---

## Step 9. Demo video (60-90 seconds)

1. (5s) Title: problem in one line.
2. (20s) Speak a Marathi sentence into the mic -> form fills -> you correct one field (shows the confirm step).
3. (25s) Results: open one card, show the reasons with ticks/crosses, tick two documents, press *Explain in simple words*, show the official link and "last verified".
4. (15s) Enter a profile that matches nothing -> point to the anonymous log note -> show `gap_log` row in Supabase.
5. (10s) One slide: Flutter + Supabase tables/rules + Gemini, "AI understands, rules decide".

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| Home screen shows yellow "Setup needed" | `config.dart` still has `PASTE_...` values |
| Results say "Could not reach the server" | wrong Supabase URL/key, or `02_eligibility.sql` not run; the red error text under it names the cause |
| "Understand" always says AI helper not reachable | function not deployed, **Verify JWT still on**, `GEMINI_API_KEY` missing, or model name outdated (set `GEMINI_MODEL`). Check *Edge Functions -> smart-assist -> Logs* |
| Mic does nothing / "not available" | allow microphone permission; confirm the manifest lines from Step 5; on emulators use a real phone |
| Marathi speech not recognised | install the Marathi/Hindi voice pack in Google app settings; otherwise type |
| Gradle `minSdk` error | set `minSdk = 24` |
| Web page blank after deploy | the workflow must pass `--base-href` (already in `pages.yml`); repo name must match the URL |
| Any Dart error | run `flutter analyze`, send me the output |

---

## Honest notes (put these in your README)

- Scheme data was compiled from official pages on 2026-12-15; a few official portals could not be fetched, so each scheme has a "verified note". Rules and amounts change: the app says to confirm at the official portal.
- The prototype covers 18 schemes, not all of Maharashtra's schemes.
- Voice uses the phone's built-in speech recognizer, which is why Marathi quality depends on the device.
- Gemini free-tier limits and model names change; check AI Studio.
- Confirm the submission deadline and the exact LinkedIn tag with the organizers.
