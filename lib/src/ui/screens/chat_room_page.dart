import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ai_tutor.dart';
import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class ChatRoomPage extends ConsumerStatefulWidget {
  final String sessionId;
  const ChatRoomPage({super.key, required this.sessionId});

  @override
  ConsumerState<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends ConsumerState<ChatRoomPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _typing = false;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final prefill = GoRouterState.of(context).uri.queryParameters['prefill'];
    if (prefill != null && prefill.isNotEmpty) {
      _input.text = prefill;
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    final words = wordCount(text);
    if (words == 0 || words > AiTutor.limit || _typing) return;
    _input.clear();
    ref.read(appStateProvider.notifier).addUserMessage(widget.sessionId, text);
    setState(() => _typing = true);
    _scrollToBottom();
    await Future.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;
    ref.read(appStateProvider.notifier).addReply(widget.sessionId);
    setState(() => _typing = false);
    _scrollToBottom();
  }

  Future<void> _delete(String title) async {
    final ok = await showClayDialog(
      context,
      eyebrow: 'D-02 · HAPUS SESI',
      title: 'Hapus sesi ini?',
      body: 'Tindakan tidak bisa dibatalkan. Sesi "$title" akan hilang dari riwayat.',
      confirmLabel: 'HAPUS',
    );
    if (ok && mounted) {
      ref.read(appStateProvider.notifier).deleteSession(widget.sessionId);
      context.go('/ai');
    }
  }

  void _sources(List<SourceRef> refs) {
    final c = Clay.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(S.gutter, S.lg, S.gutter, S.lg),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.line, width: 2),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('D-07 · SUMBER JAWABAN', style: AppText.label(10, c.muted))),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: PixelIcon(PixelSprites.close, size: 20, color: c.muted),
                  ),
                ],
              ),
              const SizedBox(height: S.xs),
              Text(
                'Jawaban diambil dari modul materi, bukan dari internet.',
                style: AppText.body(12, c.muted),
              ),
              const SizedBox(height: S.sm),
              for (final r in refs)
                Padding(
                  padding: const EdgeInsets.only(bottom: S.xs),
                  child: Container(
                    padding: const EdgeInsets.all(S.sm),
                    decoration: BoxDecoration(
                      color: c.inset,
                      border: Border.all(color: c.line, width: 2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title, style: AppText.label(12, c.ink)),
                        const SizedBox(height: 2),
                        Text(r.excerpt, style: AppText.body(12.5, c.muted)),
                        const SizedBox(height: 4),
                        Text(r.moduleId, style: AppText.label(9, c.muted)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final c = Clay.of(context);
    final session = state.session(widget.sessionId);

    if (session == null) {
      return ClayScaffold(
        child: Padding(
          padding: const EdgeInsets.all(S.gutter),
          child: Column(
            children: [
              TopBack(label: 'AI Tutor', onTap: () => context.go('/ai')),
              const SizedBox(height: S.lg),
              EmptyState(
                body: 'Sesi ini sudah dihapus. Mulai chat baru dari daftar sesi.',
                action: ClayButton(
                  'KE AI TUTOR',
                  compact: true,
                  onPressed: () => context.go('/ai'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final words = wordCount(_input.text);
    final over = words > AiTutor.limit;
    final canSend = words > 0 && !over && !_typing;

    return ClayScaffold(
      safeTop: true,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(S.gutter, S.xs, S.gutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopBack(
                  label: 'AI Tutor',
                  onTap: () => context.go('/ai'),
                  trailing: GestureDetector(
                    onTap: () => _delete(session.title),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(S.xs),
                      child: PixelIcon(PixelSprites.trash, size: 20, color: c.muted),
                    ),
                  ),
                ),
                Text(session.title, style: AppText.head(18, c.ink)),
                const SizedBox(height: 2),
                Text(
                  '${session.messages.length} PESAN · ${session.platform.toUpperCase()}',
                  style: AppText.label(9, c.muted),
                ),
                const SizedBox(height: S.xs),
                ClayDivider(ornament: '◆'),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(S.gutter, S.sm, S.gutter, S.sm),
              children: [
                if (session.messages.isEmpty)
                  EmptyState(
                    title: 'Tanya apa saja, Hero!',
                    body:
                        'Aku menjawab dari materi Security Cat. Setiap jawaban punya sumber yang bisa kamu buka.',
                    mascot: Mascots.curious,
                    action: Wrap(
                      spacing: S.xs,
                      runSpacing: S.xs,
                      children: [
                        for (final s in [
                          'Kenapa prepared statement lebih aman?',
                          'Apa bedanya hashing dan enkripsi?',
                          'Bagaimana MFA menahan brute force?',
                        ])
                          ClayChip(s, onTap: () => setState(() => _input.text = s)),
                      ],
                    ),
                  ),
                for (var i = 0; i < session.messages.length; i++)
                  _Bubble(
                    message: session.messages[i],
                    onSource: session.messages[i].sources.isEmpty
                        ? null
                        : () => _sources(session.messages[i].sources),
                    onFeedback: (value) => ref
                        .read(appStateProvider.notifier)
                        .setFeedback(widget.sessionId, i, value),
                  ),
                if (_typing)
                  Padding(
                    padding: const EdgeInsets.only(bottom: S.sm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border.all(color: Clay.accent2, width: 2),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomRight: Radius.circular(18),
                          bottomLeft: Radius.circular(7),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TypingDots(color: c.ink),
                          const SizedBox(width: S.xs),
                          Text('SECURITY CAT IS THINKING…', style: AppText.label(9, c.muted)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(S.gutter, S.xs, S.gutter, S.xs),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.line, width: 2)),
              boxShadow: [BoxShadow(color: c.shadow, blurRadius: 24, offset: const Offset(0, -10))],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: c.inset,
                            border: Border.all(color: c.line, width: 2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: TextField(
                            controller: _input,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.newline,
                            onChanged: (_) => setState(() {}),
                            style: AppText.body(14.5, c.ink),
                            cursorColor: c.signal,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              hintText: 'Tanya soal keamanan siber…',
                              hintStyle: AppText.body(13.5, c.muted),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: S.xs),
                      GestureDetector(
                        onTap: canSend ? _send : null,
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: canSend ? Clay.accent : c.inset,
                            border: Border.all(color: canSend ? Clay.accentDeep : c.line, width: 2.5),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: canSend
                                ? [
                                    const BoxShadow(color: Clay.accentDeep, offset: Offset(0, 4), blurRadius: 0),
                                    BoxShadow(color: c.shadow, blurRadius: 16, offset: const Offset(0, 8)),
                                  ]
                                : null,
                          ),
                          child: Text('>', style: AppText.label(18, canSend ? Clay.accentInk : c.muted)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$words/${AiTutor.limit}',
                      style: AppText.label(9, over ? c.dangerText : c.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onSource;
  final ValueChanged<int> onFeedback;
  const _Bubble({required this.message, this.onSource, required this.onFeedback});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final user = message.fromUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .86),
        margin: const EdgeInsets.only(bottom: S.sm),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: user
              ? Color.alphaBlend(Clay.accent.withValues(alpha: .08), c.surface)
              : c.surface,
          border: Border.all(color: user ? Clay.accent : Clay.accent2, width: 2),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(user ? 20 : 7),
            bottomRight: Radius.circular(user ? 7 : 20),
          ),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message.text, style: AppText.body(14, c.ink)),
            const SizedBox(height: 6),
            Wrap(
              spacing: S.xs,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (message.sources.isNotEmpty && onSource != null)
                  GestureDetector(
                    onTap: onSource,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.inset,
                        border: Border.all(color: c.line, width: 2),
                        borderRadius: BorderRadius.circular(R.pill),
                      ),
                      child: Text(
                        '◆ SOURCE · ${message.sources.length}',
                        style: AppText.label(9, c.muted),
                      ),
                    ),
                  ),
                if (message.fallback)
                  Text('FALLBACK', style: AppText.label(8, c.dangerText)),
                if (!user) ...[
                  _fb(context, '▲', message.feedback == 1, () => onFeedback(1)),
                  _fb(context, '▼', message.feedback == -1, () => onFeedback(-1)),
                ],
                Text(clock(message.time), style: AppText.label(8, c.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fb(BuildContext context, String glyph, bool active, VoidCallback onTap) {
    final c = Clay.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Clay.accent3 : c.surface,
          border: Border.all(color: active ? Clay.accent3Deep : c.line, width: 2),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(glyph, style: TextStyle(fontSize: 10, color: active ? Clay.accentInk : c.muted)),
      ),
    );
  }
}
