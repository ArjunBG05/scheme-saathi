// FILE: lib/config.dart
// Paste your Supabase values below (Supabase dashboard -> Project Settings -> API / API Keys).
// The anon / publishable key is designed to be public, so it is fine inside the app.
// NEVER paste your Gemini key or any "secret" / "service_role" key here.

class AppConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://sndadnigxhhkldfawlox.supabase.co', // e.g. https://abcdxyz.supabase.co
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_ntSlHy7Eo-Sf3OwUNT5Njw_5gEVBU_O',
  );

  // Name of the Edge Function you deploy from supabase/edge-function/smart-assist/index.ts
  static const String assistFunction = 'smart-assist';

  static bool get isConfigured =>
      !supabaseUrl.startsWith('PASTE_') && !supabaseAnonKey.startsWith('PASTE_');
}
