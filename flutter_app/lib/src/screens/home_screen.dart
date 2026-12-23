import 'package:flutter/material.dart';
import 'package:flutter_screen_overlay/flutter_screen_overlay.dart';

import '../services/secure_settings.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _settings = SecureSettings();
  final _keyController = TextEditingController();
  final _modelController = TextEditingController();
  bool _obscureKey = true;
  bool _hasPermission = false;
  bool _overlayActive = false;
  bool _busy = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _keyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshOverlayState();
  }

  Future<void> _load() async {
    final key = await _settings.readApiKey();
    final model = await _settings.readModel();
    _keyController.text = key ?? '';
    _modelController.text = model;
    await _refreshOverlayState();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _refreshOverlayState() async {
    final permission = await FlutterScreenOverlay.isPermissionGranted();
    final active = await FlutterScreenOverlay.isActive();
    if (!mounted) return;
    setState(() {
      _hasPermission = permission;
      _overlayActive = active;
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    await _settings.saveApiKey(_keyController.text);
    await _settings.saveModel(
      _modelController.text.isEmpty
          ? SecureSettings.defaultModel
          : _modelController.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = 'Settings saved securely on this device.';
    });
  }

  Future<void> _requestPermission() async {
    await FlutterScreenOverlay.requestPermission();
    await _refreshOverlayState();
  }

  Future<void> _toggleBubble() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await _save();
      if (_keyController.text.trim().isEmpty) {
        throw Exception('Add your OpenAI API key first.');
      }
      if (!await FlutterScreenOverlay.isPermissionGranted()) {
        await FlutterScreenOverlay.requestPermission();
        throw Exception(
          'Grant “Display over other apps”, then return and try again.',
        );
      }

      if (await FlutterScreenOverlay.isActive()) {
        await FlutterScreenOverlay.closeOverlay();
      } else {
        await FlutterScreenOverlay.warmUp();
        await FlutterScreenOverlay.showOverlay(
          height: 76,
          width: 76,
          alignment: OverlayAlignment.centerRight,
          flag: OverlayFlag.defaultFlag,
          overlayTitle: 'ToneThree bubble is active',
          overlayContent: 'Tap the bubble to rewrite a thought',
          visibility: NotificationVisibility.visibilityPrivate,
          enableDrag: true,
          positionGravity: PositionGravity.auto,
        );
      }
      await _refreshOverlayState();
    } catch (error) {
      if (mounted) {
        setState(
          () => _message = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ToneThree'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Image.asset(
              'assets/tonethree-logo.png',
              width: 38,
              height: 38,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _busy && _modelController.text.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Your writing assistant, anywhere.',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Keep a draggable bubble above other Android apps. Tap it whenever a rough thought needs Natural, Personal, and Viral versions.',
                    style: TextStyle(color: toneThreeMuted, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'OpenAI settings',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _keyController,
                            obscureText: _obscureKey,
                            autocorrect: false,
                            enableSuggestions: false,
                            decoration: InputDecoration(
                              labelText: 'API key',
                              hintText: 'sk-…',
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscureKey = !_obscureKey),
                                icon: Icon(
                                  _obscureKey
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _modelController,
                            decoration: const InputDecoration(
                              labelText: 'Model',
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.tonalIcon(
                            onPressed: _busy ? null : _save,
                            icon: const Icon(Icons.lock_rounded),
                            label: const Text('Save securely'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _hasPermission
                                    ? Icons.check_circle_rounded
                                    : Icons.warning_amber_rounded,
                                color: _hasPermission
                                    ? toneThreeLime
                                    : Colors.amber,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _hasPermission
                                      ? 'Overlay permission granted'
                                      : 'Overlay permission required',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!_hasPermission) ...[
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _requestPermission,
                              child: const Text('Grant display permission'),
                            ),
                          ],
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: _busy ? null : _toggleBubble,
                            icon: Icon(
                              _overlayActive
                                  ? Icons.close_rounded
                                  : Icons.bubble_chart_rounded,
                            ),
                            label: Text(
                              _overlayActive
                                  ? 'Stop floating bubble'
                                  : 'Start floating bubble',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _message!,
                      style: const TextStyle(color: toneThreeMuted),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Text(
                    'Your API key is encrypted by Android Keystore. It is sent only to api.openai.com. A key embedded in any mobile app can still be recovered from a compromised device, so use a personal restricted key and monitor its usage.',
                    style: TextStyle(
                      color: toneThreeMuted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
