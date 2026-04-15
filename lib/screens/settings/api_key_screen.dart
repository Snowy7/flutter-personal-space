import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../services/ai_service.dart';

class ApiKeyScreen extends StatefulWidget {
  const ApiKeyScreen({super.key});

  @override
  State<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends State<ApiKeyScreen> {
  final _ctrl = TextEditingController();
  bool _hasKey = false;
  bool _obscure = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final has = await AiService.instance.hasKey();
    if (mounted) setState(() => _hasKey = has);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await AiService.instance.setKey(_ctrl.text.trim());
    HapticFeedback.lightImpact();
    await _check();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API key saved')),
      );
      setState(() => _saving = false);
      _ctrl.clear();
    }
  }

  Future<void> _clear() async {
    await AiService.instance.clearKey();
    await _check();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API key removed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('AI settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border.all(color: cs.outline),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Icon(_hasKey ? LucideIcons.checkCircle : LucideIcons.xCircle,
                  color: _hasKey
                      ? const Color(0xFF35C38F)
                      : cs.onSurface.withValues(alpha: 0.5)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _hasKey
                      ? 'API key stored. AI chat is enabled.'
                      : 'No API key saved. Paste one below.',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          Text('Anthropic API key',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall!
                  .copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            'Get one at console.anthropic.com — stored securely on-device using the Android Keystore / iOS Keychain.',
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: 'sk-ant-...',
              suffixIcon: IconButton(
                icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving…' : 'Save key'),
          ),
          if (_hasKey) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: _clear,
              child: const Text('Remove stored key'),
            ),
          ],
        ],
      ),
    );
  }
}
