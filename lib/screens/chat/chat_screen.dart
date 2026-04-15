import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../providers/chat_provider.dart';
import '../../services/ai_service.dart';
import '../../theme/app_colors.dart';
import '../settings/api_key_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _hasKey = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final h = await AiService.instance.hasKey();
    if (mounted) setState(() => _hasKey = h);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    final chat = context.read<ChatProvider>();
    await chat.send(text);
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final chat = context.watch<ChatProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI chat'),
        actions: [
          IconButton(
            tooltip: 'Clear history',
            icon: const Icon(LucideIcons.trash2),
            onPressed: chat.messages.isEmpty ? null : () => chat.clear(),
          ),
          IconButton(
            tooltip: 'API settings',
            icon: const Icon(LucideIcons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
              );
              _check();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: !_hasKey
                ? _NoKey(onAdd: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ApiKeyScreen()),
                    );
                    _check();
                  })
                : chat.messages.isEmpty
                    ? const _WelcomeSuggestions()
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                        itemCount: chat.messages.length + (chat.loading ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == chat.messages.length) {
                            return const _TypingBubble();
                          }
                          final m = chat.messages[i];
                          return _Bubble(
                            text: m.text,
                            mine: m.role == 'user',
                          );
                        },
                      ),
          ),
          if (chat.error != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.red.withValues(alpha: 0.1),
                border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                const Icon(LucideIcons.alertCircle,
                    color: AppColors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(chat.error!,
                      style: const TextStyle(color: AppColors.red)),
                ),
              ]),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: cs.outline),
                ),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.newline,
                      enabled: _hasKey,
                      decoration: InputDecoration(
                        hintText: _hasKey
                            ? 'Message Claude…'
                            : 'Add an API key to start',
                        border: InputBorder.none,
                        filled: false,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  GestureDetector(
                    onTap: (_hasKey && !chat.loading) ? _send : null,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: (_hasKey && !chat.loading)
                            ? AppColors.brandGradient
                            : null,
                        color: (_hasKey && !chat.loading)
                            ? null
                            : cs.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.send,
                        size: 18,
                        color: (_hasKey && !chat.loading)
                            ? Colors.white
                            : cs.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoKey extends StatelessWidget {
  const _NoKey({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                gradient: AppColors.brandGradient,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(LucideIcons.sparkles,
                  color: Colors.white, size: 32),
            ),
            const SizedBox(height: 18),
            Text('Add your Claude API key',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge!
                    .copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              'Chat runs directly against Anthropic\'s API — bring your own key, pay nothing to us. Stored in the OS keychain.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 22),
            ElevatedButton(onPressed: onAdd, child: const Text('Add API key')),
          ],
        ),
      ),
    );
  }
}

class _WelcomeSuggestions extends StatelessWidget {
  const _WelcomeSuggestions();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prompts = [
      'Plan my day',
      'Summarise last week',
      'Draft a task: ',
      'Give me a focus routine',
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          width: 60,
          height: 60,
          margin: const EdgeInsets.only(top: 40),
          decoration: const BoxDecoration(
            gradient: AppColors.brandGradient,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(LucideIcons.sparkles,
              color: Colors.white, size: 28),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text('How can I help?',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 24),
        for (final p in prompts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                final chat = context.read<ChatProvider>();
                chat.send(p);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border.all(color: cs.outline),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  const Icon(LucideIcons.sparkles,
                      color: AppColors.brand, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(p,
                          style:
                              const TextStyle(fontWeight: FontWeight.w500))),
                  Icon(LucideIcons.arrowUpRight,
                      size: 16,
                      color: cs.onSurface.withValues(alpha: 0.5)),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});
  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          gradient: mine ? AppColors.brandGradient : null,
          color: mine ? null : cs.surface,
          border: mine ? null : Border.all(color: cs.outline),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 6),
            bottomRight: Radius.circular(mine ? 6 : 18),
          ),
        ),
        child: SelectableText(
          text,
          style: TextStyle(
            color: mine ? Colors.white : cs.onSurface,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outline),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
            bottomLeft: Radius.circular(6),
          ),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                final t = (_c.value + i * 0.2) % 1.0;
                final opacity = (0.3 + 0.7 * (t < 0.5 ? t * 2 : (1 - t) * 2))
                    .clamp(0.0, 1.0);
                return Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: opacity),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
