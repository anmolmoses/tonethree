import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screen_overlay/flutter_screen_overlay.dart';

import '../models/variations.dart';
import '../services/openai_service.dart';
import '../services/secure_settings.dart';
import '../theme.dart';
import '../widgets/variation_tabs.dart';

class ToneThreeOverlayApp extends StatelessWidget {
  const ToneThreeOverlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildToneThreeTheme(),
      home: const OverlayComposer(),
    );
  }
}

class OverlayComposer extends StatefulWidget {
  const OverlayComposer({super.key});

  @override
  State<OverlayComposer> createState() => _OverlayComposerState();
}

class _OverlayComposerState extends State<OverlayComposer> {
  final _draftController = TextEditingController();
  final _settings = SecureSettings();
  final _openAi = OpenAiService();
  bool _expanded = false;
  bool _loading = false;
  Variations? _variations;
  String? _error;

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  Future<void> _expand() async {
    await FlutterScreenOverlay.updateFlag(OverlayFlag.focusPointer);
    await FlutterScreenOverlay.resizeOverlay(370, 650, false);
    if (mounted) setState(() => _expanded = true);
  }

  Future<void> _collapse() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (mounted) setState(() => _expanded = false);
    await FlutterScreenOverlay.updateFlag(OverlayFlag.defaultFlag);
    await FlutterScreenOverlay.resizeOverlay(76, 76, true);
  }

  Future<void> _rewrite() async {
    final draft = _draftController.text.trim();
    if (draft.isEmpty) {
      setState(() => _error = 'Paste or type a rough thought first.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _variations = null;
    });
    try {
      final key = await _settings.readApiKey();
      if (key == null || key.isEmpty) {
        throw const OpenAiException(
          'Open ToneThree and save an API key first.',
        );
      }
      final result = await _openAi.rewrite(
        apiKey: key,
        model: await _settings.readModel(),
        draft: draft,
      );
      if (mounted) setState(() => _variations = result);
    } on TimeoutException {
      if (mounted) setState(() => _error = 'OpenAI took too long. Try again.');
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_expanded) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _expand,
          customBorder: const CircleBorder(),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: toneThreeBackground,
              border: Border.all(color: toneThreeLime, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 12),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/tonethree-logo.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: toneThreeBackground,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: toneThreeBorder),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/tonethree-logo.png',
                      width: 36,
                      height: 36,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ToneThree',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'Same voice. Three directions.',
                          style: TextStyle(color: toneThreeMuted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _collapse,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  IconButton(
                    onPressed: FlutterScreenOverlay.closeOverlay,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _draftController,
                minLines: 3,
                maxLines: 5,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Paste or type your rough thought…',
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _loading ? null : _rewrite,
                icon: _loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_rounded),
                label: Text(_loading ? 'Writing…' : 'Create 3 variations'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
              if (_variations != null) ...[
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    child: VariationTabs(variations: _variations!),
                  ),
                ),
              ] else
                const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
