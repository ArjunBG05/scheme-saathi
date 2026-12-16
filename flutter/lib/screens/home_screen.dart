import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../config.dart';
import '../fields.dart';
import '../services/extractor.dart';
import '../strings.dart';
import 'results_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String lang = 'mr'; // Marathi first
  final _text = TextEditingController();
  final Map<String, dynamic> _profile = {};
  final Map<String, TextEditingController> _numCtrl = {};

  final _speech = stt.SpeechToText();
  bool _speechReady = false;
  bool _listening = false;

  bool _busy = false;
  bool _understood = false;
  String? _banner;
  int _filled = 0;

  // Shown on screen so we can verify which speech locale was selected.
  String? _voiceLocale;

  @override
  void dispose() {
    _text.dispose();
    for (final c in _numCtrl.values) {
      c.dispose();
    }
    _speech.stop();
    super.dispose();
  }

  String t(String k) => S.t(lang, k);

  TextEditingController _ctrlFor(String key) =>
      _numCtrl.putIfAbsent(key, () => TextEditingController());

  // ---------------- voice ----------------

  Future<String> _pickLocale() async {
    // Chrome commonly uses "mr-IN"; Android commonly uses "mr_IN".
    final fallback = kIsWeb ? '$lang-IN' : '${lang}_IN';

    try {
      final locales = await _speech.locales();
      final matches = locales
          .where((l) => l.localeId
              .toLowerCase()
              .replaceAll('-', '_')
              .startsWith('${lang}_'))
          .toList();

      if (matches.isNotEmpty) {
        final india = matches
            .where((l) => l.localeId.toUpperCase().endsWith('IN'))
            .toList();

        return india.isNotEmpty ? india.first.localeId : matches.first.localeId;
      }
    } catch (_) {
      // Use the platform-specific fallback if locale discovery fails.
    }

    return fallback;
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) {
        setState(() => _listening = false);
      }
      return;
    }

    if (!_speechReady) {
      try {
        _speechReady = await _speech.initialize(
          onError: (_) {
            if (mounted) {
              setState(() => _listening = false);
            }
          },
          onStatus: (s) {
            if ((s == 'done' || s == 'notListening') && mounted) {
              setState(() => _listening = false);
            }
          },
        );
      } catch (_) {
        _speechReady = false;
      }
    }

    if (!_speechReady) {
      if (mounted) {
        setState(() => _banner = t('mic_unavailable'));
      }
      return;
    }

    final localeId = await _pickLocale();

    if (!mounted) return;

    setState(() {
      _listening = true;
      _banner = null;
      _voiceLocale = localeId;
    });

    await _speech.listen(
      localeId: localeId,
      listenOptions: stt.SpeechListenOptions(partialResults: true),
      onResult: (r) {
        if (!mounted) return;
        setState(() => _text.text = r.recognizedWords);
      },
    );
  }

  // ---------------- AI understanding ----------------

  Future<void> _understand() async {
    if (_listening) {
      await _speech.stop();
    }

    setState(() {
      _busy = true;
      _banner = null;
      _listening = false;
    });

    final res = await extractProfile(_text.text, lang);

    if (!mounted) return;

    setState(() {
      _busy = false;
      _understood = true;
      _filled = res.fields.length;

      res.fields.forEach((k, v) {
        _profile[k] = v;
        final f = fieldByKey(k);
        if (f != null && f.isNumber) {
          _ctrlFor(k).text = '$v';
        }
      });

      if (_text.text.trim().isEmpty) {
        _banner = null;
      } else if (res.fields.isEmpty) {
        _banner = t('nothing_found');
      } else if (!res.usedAi) {
        _banner = t('used_offline');
      }
    });
  }

  void _find() {
    final clean = sanitizeProfile(_profile);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          profile: clean,
          lang: lang,
          originalText: _text.text,
        ),
      ),
    );
  }

  // ---------------- form widgets ----------------

  Widget _fieldWidget(FieldDef f) {
    final label = tr(f.label, lang);

    if (f.isNumber) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: _ctrlFor(f.key),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: label),
          onChanged: (v) {
            final n = int.tryParse(v.trim());
            if (n == null) {
              _profile.remove(f.key);
            } else {
              _profile[f.key] = n;
            }
          },
        ),
      );
    }

    final current = (_profile[f.key] as String?) ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            isDense: true,
            value: current,
            items: [
              DropdownMenuItem(
                value: '',
                child: Text(
                  t('skip'),
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              for (final o in f.options)
                DropdownMenuItem(
                  value: o.value,
                  child: Text(tr(o.label, lang)),
                ),
            ],
            onChanged: (v) => setState(() {
              if (v == null || v.isEmpty) {
                _profile.remove(f.key);
              } else {
                _profile[f.key] = v;
              }
            }),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('title')),
        backgroundColor: cs.primaryContainer,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'mr', label: Text('मराठी')),
                    ButtonSegment(value: 'hi', label: Text('हिंदी')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {lang},
                  onSelectionChanged: (s) => setState(() => lang = s.first),
                ),
                const SizedBox(height: 12),
                Text(
                  t('tagline'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (!AppConfig.isConfigured)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    color: Colors.amber.shade100,
                    child: Text(t('setup_needed')),
                  ),
                const SizedBox(height: 16),
                Text(
                  t('say_it'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _text,
                  minLines: 3,
                  maxLines: 6,
                  maxLength: 800,
                  decoration: InputDecoration(
                    hintText: t('hint'),
                    hintMaxLines: 4,
                  ),
                ),
                Row(
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _toggleMic,
                      icon: Icon(
                        _listening ? Icons.stop_circle : Icons.mic,
                      ),
                      label: Text(_listening ? t('listening') : t('mic')),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: _busy ? null : _understand,
                        child: _busy
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(t('understand')),
                      ),
                    ),
                  ],
                ),
                if (_voiceLocale != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Voice language: $_voiceLocale',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (_banner != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _banner!,
                      style: TextStyle(color: cs.error),
                    ),
                  ),
                const Divider(height: 32),
                Text(
                  t('confirm_title'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (_understood && _filled > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '✓ $_filled ${t('filled_n')}',
                      style: TextStyle(color: cs.primary),
                    ),
                  ),
                const SizedBox(height: 12),
                for (final sec in kSections) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: Text(
                      t('sec_$sec'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  for (final f in kFields.where((f) => f.section == sec))
                    _fieldWidget(f),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: AppConfig.isConfigured ? _find : null,
                    child: Text(
                      t('find'),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  t('privacy'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
