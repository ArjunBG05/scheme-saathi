// FILE: lib/screens/results_screen.dart
import 'package:flutter/material.dart';

import '../models.dart';
import '../services/eligibility_service.dart';
import '../strings.dart';
import '../widgets/scheme_card.dart';

class ResultsScreen extends StatefulWidget {
  final Map<String, dynamic> profile;
  final String lang;
  final String originalText;
  const ResultsScreen({super.key, required this.profile, required this.lang, required this.originalText});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final _service = EligibilityService();
  late Future<List<SchemeResult>> _future;
  bool _autoLogged = false;
  bool _gapSent = false;
  final _gapText = TextEditingController();

  String t(String k) => S.t(widget.lang, k);

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _gapText.dispose();
    super.dispose();
  }

  Future<List<SchemeResult>> _load() async {
    final list = await _service.check(widget.profile);
    // Feedback loop: nothing matched at all -> log it (anonymous) so we know which schemes to add.
    if (!list.any((s) => s.status != 'not_eligible') && !_autoLogged) {
      _autoLogged = true;
      await _service.logGap(kind: 'auto', lang: widget.lang, profile: widget.profile);
    }
    return list;
  }

  Widget _group(String title, List<SchemeResult> items, {required bool openFirst}) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
          child: Text('$title (${items.length})', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ),
        for (var i = 0; i < items.length; i++)
          SchemeCard(
            key: ValueKey(items[i].id),
            scheme: items[i],
            lang: widget.lang,
            profile: widget.profile,
            initiallyExpanded: openFirst && i == 0,
            service: _service,
          ),
      ],
    );
  }

  Widget _gapBox(bool noneMatched) {
    return Card(
      margin: const EdgeInsets.only(top: 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (noneMatched) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t('gap_logged_auto'))),
            Text(t('gap_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(t('gap_body')),
            const SizedBox(height: 8),
            if (_gapSent)
              Text(t('gap_thanks'), style: TextStyle(color: Theme.of(context).colorScheme.primary))
            else ...[
              TextField(
                controller: _gapText,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () async {
                    final msg = _gapText.text.trim();
                    if (msg.isEmpty) return;
                    await _service.logGap(kind: 'user', message: msg, lang: widget.lang, profile: widget.profile);
                    if (mounted) setState(() => _gapSent = true);
                  },
                  child: Text(t('gap_send')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('results')), backgroundColor: Theme.of(context).colorScheme.primaryContainer),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: FutureBuilder<List<SchemeResult>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(t('loading')),
                  ]));
                }
                if (snap.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(t('error_net')),
                      const SizedBox(height: 8),
                      Text('${snap.error}', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: () => setState(() => _future = _load()), child: const Text('Retry')),
                    ]),
                  );
                }
                final all = snap.data ?? [];
                final eligible = all.where((s) => s.status == 'eligible').toList();
                final maybe = all.where((s) => s.status == 'maybe').toList();
                final not = all.where((s) => s.status == 'not_eligible').toList();
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(t('back')),
                    ),
                    _group(t('g_eligible'), eligible, openFirst: true),
                    _group(t('g_maybe'), maybe, openFirst: eligible.isEmpty),
                    _group(t('g_not'), not, openFirst: false),
                    _gapBox(eligible.isEmpty && maybe.isEmpty),
                    const SizedBox(height: 16),
                    Text(t('privacy'), style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
