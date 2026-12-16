// FILE: lib/widgets/scheme_card.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../fields.dart';
import '../models.dart';
import '../services/eligibility_service.dart';
import '../strings.dart';
import '../utils.dart';

class SchemeCard extends StatefulWidget {
  final SchemeResult scheme;
  final String lang;
  final Map<String, dynamic> profile;
  final bool initiallyExpanded;
  final EligibilityService service;
  const SchemeCard({
    super.key,
    required this.scheme,
    required this.lang,
    required this.profile,
    required this.initiallyExpanded,
    required this.service,
  });

  @override
  State<SchemeCard> createState() => _SchemeCardState();
}

class _SchemeCardState extends State<SchemeCard> {
  late final Set<int> _ticked = {};
  String? _explanation;
  bool _explaining = false;
  bool _explainFailed = false;

  String t(String k) => S.t(widget.lang, k);

  Color get _color {
    switch (widget.scheme.status) {
      case 'eligible':
        return Colors.green.shade700;
      case 'maybe':
        return Colors.orange.shade800;
      default:
        return Colors.red.shade700;
    }
  }

  List<String> _reasonLines() {
    final out = <String>[];
    for (final r in widget.scheme.rules) {
      final mark = r.result == 'pass' ? '✓' : (r.result == 'fail' ? '✗' : '?');
      final f = fieldByKey(r.field);
      final you = (r.actual != null && f != null) ? ' (${t('you')}: ${valueLabel(f, r.actual!, widget.lang)})' : '';
      final status = r.result == 'unknown' ? ' — ${t('rule_unknown')}' : '';
      out.add('$mark ${ruleSentence(r.field, r.op, r.required, widget.lang)}$you$status');
    }
    return out;
  }

  Future<void> _explain() async {
    setState(() {
      _explaining = true;
      _explainFailed = false;
    });
    final text = await widget.service.explain(widget.scheme, _reasonLines(), widget.lang);
    if (!mounted) return;
    setState(() {
      _explaining = false;
      _explanation = text;
      _explainFailed = text == null;
    });
  }

  Future<void> _open(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scheme;
    final lines = _reasonLines();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        initiallyExpanded: widget.initiallyExpanded,
        shape: const Border(),
        leading: Icon(
          s.status == 'eligible' ? Icons.check_circle : (s.status == 'maybe' ? Icons.help : Icons.cancel),
          color: _color,
        ),
        title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${s.level} · ${s.category}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${t('benefit')}: ${s.benefit}'),
          const SizedBox(height: 10),
          Text(t('why'), style: const TextStyle(fontWeight: FontWeight.bold)),
          for (final line in lines) Padding(padding: const EdgeInsets.only(top: 2), child: Text(line)),
          if (s.documents.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(t('docs'), style: const TextStyle(fontWeight: FontWeight.bold)),
            for (var i = 0; i < s.documents.length; i++)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _ticked.contains(i),
                title: Text(s.documents[i]),
                onChanged: (v) => setState(() => v == true ? _ticked.add(i) : _ticked.remove(i)),
              ),
          ],
          if (s.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(t('also_check'), style: const TextStyle(fontWeight: FontWeight.bold)),
            for (final n in s.notes) Padding(padding: const EdgeInsets.only(top: 2), child: Text('• $n')),
          ],
          const SizedBox(height: 10),
          if (_explanation != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
              child: Text(_explanation!),
            ),
          if (_explainFailed) Text(t('explain_fail'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _explaining ? null : _explain,
                icon: _explaining
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome),
                label: Text(t('explain')),
              ),
              if (s.applyUrl != null && s.applyUrl!.isNotEmpty)
                FilledButton.icon(
                  onPressed: () => _open(s.applyUrl),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(t('apply')),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (s.sourceUrl != null && s.sourceUrl!.isNotEmpty)
            InkWell(
              onTap: () => _open(s.sourceUrl),
              child: Text('${t('source')}: ${s.sourceUrl}', style: const TextStyle(decoration: TextDecoration.underline, fontSize: 12)),
            ),
          if (s.lastVerified != null)
            Text('${t('verified')}: ${s.lastVerified}${s.verifiedNote != null && s.verifiedNote!.isNotEmpty ? ' — ${s.verifiedNote}' : ''}',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}
