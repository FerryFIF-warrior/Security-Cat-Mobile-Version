import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ai_tutor.dart';
import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/controllers/auth_controller.dart';
import '../../data/controllers/chat_controllers.dart';
import '../../data/controllers/content_controllers.dart';
import '../../data/models.dart';
import '../../data/seed.dart';
import '../widgets/api_states.dart';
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
  bool _sending = false;
  String? _pendingText;
  bool _prefilled = false;
  bool _deleting = false;

  /// Salinan lokal pesan; null = ikuti provider. Diisi dari turn server/fallback.
  List<ChatMessage>? _messages;
  final Set<int> _feedbackBusy = {};
  String? _sendError;
  String? _feedbackError;
  String? _offlineNotice;

  int? get _id => int.tryParse(widget.sessionId);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    // Test widget tanpa GoRouter tidak punya GoRouterState.
    if (GoRouter.maybeOf(context) == null) return;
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

  void _goAi() {
    if (GoRouter.maybeOf(context) != null) context.go('/ai');
  }

  List<ChatMessage> _currentMessages(int id) =>
      _messages ?? ref.read(chatMessagesProvider(id)).value ?? const [];

  Future<void> _send() async {
    final id = _id;
    if (id == null) return;
    final text = _input.text.trim();
    final words = wordCount(text);
    if (words == 0 || words > AiTutor.limit || _sending) return;

    setState(() {
      _sending = true;
      _pendingText = text;
      _sendError = null;
      _feedbackError = null;
      _offlineNotice = null;
    });
    _input.clear();
    _scrollToBottom();

    try {
      final turn = await ref.read(chatRepositoryProvider).send(id, text);
      if (!mounted) return;
      final base = _currentMessages(id);
      setState(() {
        _messages = [...base, turn.userMessage, turn.assistantMessage];
        _sending = false;
        _pendingText = null;
      });
      ref.invalidate(chatSessionsProvider);
      ref.invalidate(chatMessagesProvider(id));
      _scrollToBottom();
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.offline) {
        final cached = cachedModulesForOffline(
          ref.read(activeUserIdProvider),
        );
        // Cache modul server dulu; seed hanya fallback fixture bila belum ada cache.
        final reply = AiTutor.reply(
          text,
          cached.isEmpty ? Seed.modules() : cached,
        );
        final now = DateTime.now();
        final base = _currentMessages(id);
        setState(() {
          _messages = [
            ...base,
            ChatMessage(id: null, role: 'user', text: text, time: now),
            ChatMessage(
              id: null,
              role: 'assistant',
              text: reply.text,
              time: now,
              sources: reply.sources,
              fallback: true,
              status: 'offline',
            ),
          ];
          _sending = false;
          _pendingText = null;
          _offlineNotice =
              'Tidak tersambung ke server. Jawaban ini dari mode offline dan tidak tersimpan.';
        });
        _scrollToBottom();
      } else {
        setState(() {
          _sending = false;
          _pendingText = null;
          _input.text = text;
          _sendError = error.fieldErrors['question'] ?? error.message;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _pendingText = null;
        _input.text = text;
        _sendError = 'Server tidak bisa dihubungi. Coba lagi.';
      });
    }
  }

  Future<void> _setFeedback(ChatMessage message, int value) async {
    final id = message.id;
    if (id == null || _feedbackBusy.contains(id)) return;
    final current = _currentMessages(_id!);
    final index = current.indexWhere((m) => m.id == id);
    if (index < 0) return;
    final previous = current[index].feedback;
    final nextValue = previous == value ? 0 : value;

    setState(() {
      _feedbackBusy.add(id);
      _feedbackError = null;
      _messages = [...current]..[index] = current[index].withFeedback(nextValue);
    });

    try {
      final updated = await ref.read(chatRepositoryProvider).feedback(
        id,
        nextValue,
      );
      if (!mounted) return;
      final list = [..._currentMessages(_id!)];
      final i = list.indexWhere((m) => m.id == id);
      setState(() {
        _feedbackBusy.remove(id);
        if (i >= 0) list[i] = list[i].withFeedback(updated.feedback);
        _messages = list;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      _revertFeedback(id, previous, error.message);
    } catch (_) {
      if (!mounted) return;
      _revertFeedback(id, previous, 'Gagal menyimpan feedback. Coba lagi.');
    }
  }

  void _revertFeedback(int id, int previous, String error) {
    final list = [..._currentMessages(_id!)];
    final i = list.indexWhere((m) => m.id == id);
    setState(() {
      _feedbackBusy.remove(id);
      if (i >= 0) list[i] = list[i].withFeedback(previous);
      _messages = list;
      _feedbackError = error;
    });
  }

  Future<void> _delete(String title) async {
    final id = _id;
    if (id == null || _deleting) return;
    final ok = await showClayDialog(
      context,
      eyebrow: 'D-02 · HAPUS SESI',
      title: 'Hapus sesi ini?',
      body:
          'Tindakan tidak bisa dibatalkan. Sesi "$title" akan hilang dari riwayat.',
      confirmLabel: 'HAPUS',
    );
    if (!ok || !mounted) return;
    setState(() {
      _deleting = true;
      _sendError = null;
    });
    try {
      await ref.read(chatRepositoryProvider).deleteSession(id);
      if (!mounted) return;
      ref.invalidate(chatSessionsProvider);
      ref.invalidate(chatMessagesProvider(id));
      _goAi();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _sendError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _sendError = 'Server tidak bisa dihubungi. Coba lagi.';
      });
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
                  Expanded(
                    child: Text(
                      'D-07 · SUMBER JAWABAN',
                      style: AppText.label(10, c.muted),
                    ),
                  ),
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
                        if (r.excerpt.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            r.excerpt,
                            style: AppText.body(12.5, c.muted),
                          ),
                        ],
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

  bool _isNotFound(Object? error) =>
      error is ApiException &&
      !error.offline &&
      !error.sessionExpired &&
      error.statusCode == 404;

  ChatSession? _findSession(List<ChatSession>? list) {
    if (list == null) return null;
    for (final s in list) {
      if (s.id == _id) return s;
    }
    return null;
  }

  String _errorMessage(Object? error) => error is ApiException
      ? error.message
      : 'Server tidak bisa dihubungi. Coba lagi.';

  Widget _notFound(BuildContext context) {
    return ClayScaffold(
      child: Padding(
        padding: const EdgeInsets.all(S.gutter),
        child: Column(
          children: [
            TopBack(label: 'AI Tutor', onTap: _goAi),
            const SizedBox(height: S.lg),
            EmptyState(
              body:
                  'Sesi ini sudah dihapus. Mulai chat baru dari daftar sesi.',
              action: ClayButton(
                'KE AI TUTOR',
                compact: true,
                onPressed: _goAi,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = _id;
    if (id == null) return _notFound(context);

    final c = Clay.of(context);

    ref.listen(chatMessagesProvider(id), (previous, next) {
      if (next.isLoading || next.hasError) return;
      final data = next.value;
      if (data == null || _sending) return;
      final local = _messages;
      // Jangan biarkan refresh basi menimpa pesan server/offline yang sudah tampil.
      if (local != null && data.length < local.length) return;
      if (!mounted) return;
      setState(() => _messages = List.of(data));
      if (data.isNotEmpty) _scrollToBottom();
    });

    final messagesAsync = ref.watch(chatMessagesProvider(id));
    final sessionsAsync = ref.watch(chatSessionsProvider);
    final session = _findSession(sessionsAsync.value);
    final messages = _messages ?? messagesAsync.value;

    if (messages == null &&
        messagesAsync.hasError &&
        sessionsAsync.hasValue &&
        session == null &&
        _isNotFound(messagesAsync.error)) {
      return _notFound(context);
    }

    final title = session?.title ?? 'Sesi Baru';
    final words = wordCount(_input.text);
    final over = words > AiTutor.limit;
    final canSend = words > 0 && !over && !_sending;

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
                  onTap: _goAi,
                  trailing: GestureDetector(
                    onTap: _deleting ? null : () => _delete(title),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(S.xs),
                      child: PixelIcon(
                        PixelSprites.trash,
                        size: 20,
                        color: c.muted,
                      ),
                    ),
                  ),
                ),
                Text(title, style: AppText.head(18, c.ink)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      '${messages?.length ?? 0} PESAN',
                      style: AppText.label(9, c.muted),
                    ),
                    const SizedBox(width: S.xs),
                    const ClayChip('mobile'),
                  ],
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
                if (messages == null && messagesAsync.hasError)
                  ApiError(
                    message: _errorMessage(messagesAsync.error),
                    onRetry: () => ref.invalidate(chatMessagesProvider(id)),
                  )
                else if (messages == null)
                  const ApiLoading(label: 'Memuat pesan')
                else if (messages.isEmpty &&
                    _pendingText == null &&
                    !_sending)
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
                          ClayChip(
                            s,
                            onTap: () => setState(() {
                              _input.text = s;
                              _sendError = null;
                            }),
                          ),
                      ],
                    ),
                  )
                else ...[
                  for (final m in messages)
                    _Bubble(
                      message: m,
                      onSource: m.sources.isEmpty
                          ? null
                          : () => _sources(m.sources),
                      onFeedback: (m.id != null && !m.fromUser)
                          ? (value) => _setFeedback(m, value)
                          : null,
                      feedbackEnabled:
                          m.id == null || !_feedbackBusy.contains(m.id),
                    ),
                  if (_pendingText != null)
                    _Bubble(
                      message: ChatMessage(
                        id: null,
                        role: 'user',
                        text: _pendingText!,
                        time: DateTime.now(),
                      ),
                      onFeedback: null,
                      feedbackEnabled: false,
                    ),
                  if (_sending)
                    Padding(
                      padding: const EdgeInsets.only(bottom: S.sm),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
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
                            Text(
                              'SECURITY CAT IS THINKING…',
                              style: AppText.label(9, c.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(S.gutter, S.xs, S.gutter, S.xs),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.line, width: 2)),
              boxShadow: [
                BoxShadow(
                  color: c.shadow,
                  blurRadius: 24,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_offlineNotice != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: S.xxs),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _offlineNotice!,
                          style: AppText.label(9, c.dangerText),
                        ),
                      ),
                    ),
                  if (_sendError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: S.xxs),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _sendError!,
                          style: AppText.label(9, c.dangerText),
                        ),
                      ),
                    ),
                  if (_feedbackError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: S.xxs),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _feedbackError!,
                          style: AppText.label(9, c.dangerText),
                        ),
                      ),
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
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
                            onChanged: (_) => setState(() => _sendError = null),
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
                            border: Border.all(
                              color: canSend ? Clay.accentDeep : c.line,
                              width: 2.5,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: canSend
                                ? [
                                    const BoxShadow(
                                      color: Clay.accentDeep,
                                      offset: Offset(0, 4),
                                      blurRadius: 0,
                                    ),
                                    BoxShadow(
                                      color: c.shadow,
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            '>',
                            style: AppText.label(
                              18,
                              canSend ? Clay.accentInk : c.muted,
                            ),
                          ),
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
  final ValueChanged<int>? onFeedback;
  final bool feedbackEnabled;
  const _Bubble({
    required this.message,
    this.onSource,
    required this.onFeedback,
    this.feedbackEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final user = message.fromUser;
    final offline = message.status == 'offline';
    final showFallback =
        message.fallback ||
        message.status == 'error' ||
        message.status == 'unsafe' ||
        message.status == 'not_found';
    final showFeedback = !user && message.id != null && onFeedback != null;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .86,
        ),
        margin: const EdgeInsets.only(bottom: S.sm),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: user
              ? Color.alphaBlend(Clay.accent.withValues(alpha: .08), c.surface)
              : c.surface,
          border: Border.all(
            color: user ? Clay.accent : Clay.accent2,
            width: 2,
          ),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(user ? 20 : 7),
            bottomRight: Radius.circular(user ? 7 : 20),
          ),
          boxShadow: [
            BoxShadow(color: c.shadow, blurRadius: 16, offset: const Offset(0, 6)),
          ],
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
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
                if (offline)
                  Text('OFFLINE', style: AppText.label(8, c.dangerText))
                else if (showFallback)
                  Text('FALLBACK', style: AppText.label(8, c.dangerText)),
                if (showFeedback) ...[
                  _fb(
                    context,
                    '▲',
                    message.feedback == 1,
                    feedbackEnabled ? () => onFeedback!(1) : null,
                  ),
                  _fb(
                    context,
                    '▼',
                    message.feedback == -1,
                    feedbackEnabled ? () => onFeedback!(-1) : null,
                  ),
                ],
                Text(clock(message.time), style: AppText.label(8, c.muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fb(
    BuildContext context,
    String glyph,
    bool active,
    VoidCallback? onTap,
  ) {
    final c = Clay.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Clay.accent3 : c.surface,
            border: Border.all(
              color: active ? Clay.accent3Deep : c.line,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            glyph,
            style: TextStyle(
              fontSize: 10,
              color: active ? Clay.accentInk : c.muted,
            ),
          ),
        ),
      ),
    );
  }
}
