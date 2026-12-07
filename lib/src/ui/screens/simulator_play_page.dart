import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class SimulatorPlayPage extends ConsumerStatefulWidget {
  final String sim;
  final Difficulty difficulty;
  const SimulatorPlayPage({super.key, required this.sim, required this.difficulty});

  @override
  ConsumerState<SimulatorPlayPage> createState() => _SimulatorPlayPageState();
}

class _SimulatorPlayPageState extends ConsumerState<SimulatorPlayPage> {
  /// Durasi dikirim sebagai klaim client; server memvalidasi rentangnya.
  late final DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _finish(SimResult result) {
    if (!mounted) return;
    final seconds = DateTime.now().difference(_startedAt).inSeconds.clamp(0, 1800);
    context.pushReplacement(
      '/simulasi/${widget.sim}/result',
      extra: result.withDuration(seconds),
    );
  }

  Future<void> _exit() async {
    final ok = await showClayDialog(
      context,
      eyebrow: 'D-05 · KELUAR SIMULASI',
      title: 'Keluar dari simulasi?',
      body:
          'Percobaan yang belum selesai tidak disimpan. XP hanya masuk setelah layar hasil.',
      confirmLabel: 'YA, KELUAR',
    );
    if (!ok || !mounted) return;
    // Deep links can reach /play with an empty stack.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/simulasi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final sim = state.sims.firstWhere(
      (s) => s.key == widget.sim,
      orElse: () => state.sims.first,
    );

    final child = switch (widget.sim) {
      'phishing' => _PhishingPlay(
        sim: sim,
        difficulty: widget.difficulty,
        onExit: _exit,
        onFinish: _finish,
      ),
      'bruteforce' => _BruteForcePlay(
        sim: sim,
        difficulty: widget.difficulty,
        onExit: _exit,
        onFinish: _finish,
      ),
      'sqli' => _SqliPlay(
        sim: sim,
        difficulty: widget.difficulty,
        onExit: _exit,
        onFinish: _finish,
      ),
      _ => _AuthPlay(
        sim: sim,
        difficulty: widget.difficulty,
        onExit: _exit,
        onFinish: _finish,
      ),
    };

    return Scaffold(
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayShell extends StatelessWidget {
  final String chip;
  final String status;
  final VoidCallback onExit;  final List<Widget> children;
  final Widget action;
  final String? message;
  const _PlayShell({
    required this.chip,
    required this.status,
    required this.onExit,
    required this.children,
    required this.action,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(S.gutter, S.xs, S.gutter, 0),
          child: Row(
            children: [
              ClayButton(
                'KELUAR',
                compact: true,
                prefix: '<',
                showSuffix: false,
                variant: ClayButtonVariant.ghost,
                onPressed: onExit,
              ),
              const SizedBox(width: S.sm),
              ClayChip(chip),
              const Spacer(),
              Text(status.toUpperCase(), style: AppText.label(9, c.muted)),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(S.gutter, S.sm, S.gutter, S.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ),
        if (message != null && message!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(S.gutter, 0, S.gutter, S.xxs),
            child: Text(message!.toUpperCase(), style: AppText.label(9, c.dangerText)),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: S.gutter, vertical: S.xs),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.line, width: 2)),
          ),
          child: SafeArea(top: false, child: action),
        ),
      ],
    );
  }
}

// ── H-11 · Phishing play ────────────────────────────────────────────────

class _PhishingPlay extends StatefulWidget {
  final SimInfo sim;
  final Difficulty difficulty;
  final VoidCallback onExit;
  final ValueChanged<SimResult> onFinish;
  const _PhishingPlay({
    required this.sim,
    required this.difficulty,
    required this.onExit,
    required this.onFinish,
  });

  @override
  State<_PhishingPlay> createState() => _PhishingPlayState();
}

class _PhishingPlayState extends State<_PhishingPlay> {
  int? _selected;
  String? _message;

  static const _emails = [
    (
      from: 'IT-SECURITY@KAMPUS-AC.ID',
      subject: 'Akun diblokir sementara',
      body:
          'Kami mendeteksi login tidak dikenal dari perangkat lain. Verifikasi dalam 10 menit atau akun dihapus permanen.',
      link: 'bit.ly/verifikasi-akun',
      phishing: true,
    ),
    (
      from: 'R. WIJAYA <r.wijaya@kampus.ac.id>',
      subject: 'Revisi bab 3 dikumpulkan Jumat',
      body:
          'Tolong kirim revisi lewat portal akademik seperti biasa. Tidak perlu balas email ini.',
      link: 'portal.kampus.ac.id',
      phishing: false,
    ),
    (
      from: 'PERPUSTAKAAN <pustaka@kampus.ac.id>',
      subject: 'Pengingat pengembalian buku',
      body:
          'Buku yang kamu pinjam jatuh tempo Senin. Perpanjang lewat akun perpustakaan, bukan lewat balasan email.',
      link: 'pustaka.kampus.ac.id',
      phishing: false,
    ),
  ];

  void _confirm() {
    if (_selected == null) {
      setState(() => _message = 'Pilih satu email dulu, Hero.');
      return;
    }
    final correct = _emails[_selected!].phishing;
    widget.onFinish(
      SimResult(
        sim: widget.sim.key,
        correct: correct,
        score: correct ? 90 : 0,
        answers: {'selected_email': _selected!},
        headline: correct
            ? 'Email terdeteksi sebagai phishing!'
            : 'Email itu legitimate. Coba lagi?',
        detail: correct
            ? 'Pengirimnya memakai domain kampus-ac.id, bukan kampus.ac.id. Tautan shortener dan batas waktu sepuluh menit dipakai untuk menekan keputusanmu.'
            : 'Email yang kamu pilih memakai domain kampus yang benar dan tidak meminta kredensial. Yang phishing adalah email "Akun diblokir sementara".',
        insights: widget.sim.insights,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final wide = MediaQuery.sizeOf(context).width > 720;
    final cards = [
      for (var i = 0; i < _emails.length; i++)
        PickCard(
          selected: _selected == i,
          onTap: () => setState(() {
            _selected = i;
            _message = null;
          }),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PixelIcon(PixelSprites.mail, size: 16, color: c.signal),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'DARI: ${_emails[i].from}',
                      maxLines: 2,
                      style: AppText.label(9, c.muted),
                    ),
                  ),
                  if (_selected == i)
                    Container(
                      width: 16,
                      height: 16,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Clay.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Text('✓', style: TextStyle(fontSize: 10, color: Clay.accentInk)),
                    ),
                ],
              ),
              const SizedBox(height: S.xs),
              Text(_emails[i].subject, style: AppText.label(15, c.ink, spacing: .2)),
              const SizedBox(height: 4),
              Text(_emails[i].body, style: AppText.body(12.5, c.muted)),
              const SizedBox(height: S.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: c.line, width: 1.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_emails[i].link, style: AppText.mono(11, c.signal)),
              ),
            ],
          ),
        ),
    ];

    return _PlayShell(
      chip: 'H-11 · PHISHING',
      status: '${widget.difficulty.label} · PERCOBAAN 1/1',
      onExit: widget.onExit,
      message: _message,
      action: ClayButton(
        'KONFIRMASI PILIHAN',
        block: true,
        variant: ClayButtonVariant.cta,
        onPressed: _confirm,
      ),
      children: [
        Text(
          'Satu dari tiga email ini phishing. Pilih yang paling mencurigakan, lalu konfirmasi. Tautan hanya teks — tidak ada yang bisa diklik.',
          style: AppText.body(13, c.ink),
        ),
        const SizedBox(height: S.sm),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: S.sm),
                Expanded(child: cards[i]),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: S.sm),
                cards[i],
              ],
            ],
          ),
      ],
    );
  }
}

// ── H-14 · Brute force play ─────────────────────────────────────────────

class _BruteForcePlay extends StatefulWidget {
  final SimInfo sim;
  final Difficulty difficulty;
  final VoidCallback onExit;
  final ValueChanged<SimResult> onFinish;
  const _BruteForcePlay({
    required this.sim,
    required this.difficulty,
    required this.onExit,
    required this.onFinish,
  });

  @override
  State<_BruteForcePlay> createState() => _BruteForcePlayState();
}

class _BruteForcePlayState extends State<_BruteForcePlay> {
  final _scroll = ScrollController();
  final List<String> _log = ['[00] siap. target: admin@kampus.ac.id'];
  int _attempts = 0;
  bool _blocked = false;
  bool _showDetail = false;

  int get _threshold => switch (widget.difficulty) {
    Difficulty.beginner => 5,
    Difficulty.intermediate => 10,
    Difficulty.advanced => 14,
  };

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _attempt() {
    if (_blocked) {
      widget.onFinish(
        SimResult(
          sim: widget.sim.key,
          correct: true,
          score: 70,
          answers: {'blocked': _blocked, 'attempts': _attempts},
          headline: 'Rate limiting berhasil memblokir setelah $_threshold attempt.',
          detail:
              'Setelah $_threshold percobaan, server membalas 429 dan berhenti menerima tebakan. Tanpa batas ini, penyerang bisa mencoba jutaan kombinasi.',
          insights: widget.sim.insights,
        ),
      );
      return;
    }

    setState(() {
      _attempts++;
      if (_attempts >= _threshold) {
        _blocked = true;
        _log.add('[${_attempts.toString().padLeft(2, '0')}] 429 too many requests · rate limit aktif');
      } else {
        _log.add('[${_attempts.toString().padLeft(2, '0')}] POST /login → 401 unauthorized (password: ******)');
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final wide = MediaQuery.sizeOf(context).width > 720;

    final target = ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TARGET DUMMY', style: AppText.label(10, c.muted)),
          const SizedBox(height: S.sm),
          _kv(context, 'Endpoint', 'POST /login'),
          _kv(context, 'Akun', 'admin@kampus.ac.id'),
          _kv(context, 'Batas', '$_threshold percobaan / menit'),
          const SizedBox(height: S.sm),
          ClayDivider(),
          GestureDetector(
            onTap: () => setState(() => _showDetail = !_showDetail),
            child: Text(
              _showDetail ? 'SEMBUNYIKAN DETAIL' : 'LIHAT DETAIL ATTEMPT >',
              style: AppText.label(10, c.signal),
            ),
          ),
          if (_showDetail) ...[
            const SizedBox(height: S.sm),
            CodeBox(
              title: 'Request',
              small: true,
              code:
                  'POST /login HTTP/1.1\nHost: dummy.kampus.ac.id\nContent-Type: application/json\n\n{ "email": "admin@kampus.ac.id",\n  "password": "123456" }',
            ),
          ],
        ],
      ),
    );

    final logCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('LOG PERCOBAAN', style: AppText.label(10, c.muted)),
            const Spacer(),
            Text('T6 · TERMINAL', style: AppText.label(8, c.muted)),
          ],
        ),
        const SizedBox(height: S.xs),
        Container(
          height: 190,
          decoration: BoxDecoration(
            color: c.codeBg,
            border: Border.all(color: c.line, width: 2),
            borderRadius: BorderRadius.circular(R.inset),
          ),
          child: Scrollbar(
            controller: _scroll,
            thumbVisibility: true,
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(S.sm),
              children: [
                for (final line in _log)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      line,
                      style: AppText.mono(
                        11,
                        line.contains('429')
                            ? const Color(0xFFFF8FAB)
                            : line.contains('401')
                            ? const Color(0xFFA8F04A)
                            : c.codeInk,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: S.xs),
        Text(
          _blocked
              ? 'Rate limit aktif. Tekan LIHAT HASIL.'
              : 'Setiap tekan COBA LOGIN mengirim satu permintaan.',
          style: AppText.label(9, _blocked ? c.dangerText : c.muted),
        ),
      ],
    );

    return _PlayShell(
      chip: 'H-14 · BRUTE FORCE',
      status: '$_attempts/$_threshold PERCOBAAN',
      onExit: widget.onExit,
      action: ClayButton(
        _blocked ? 'LIHAT HASIL' : 'COBA LOGIN',
        block: true,
        variant: ClayButtonVariant.cta,
        onPressed: _attempt,
      ),
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: target),
              const SizedBox(width: S.sm),
              Expanded(child: logCard),
            ],
          )
        else ...[
          target,
          const SizedBox(height: S.sm),
          logCard,
        ],
      ],
    );
  }

  Widget _kv(BuildContext context, String key, String value) {
    final c = Clay.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(key.toUpperCase(), style: AppText.label(9, c.muted))),
          Text(value, style: AppText.label(10, c.ink)),
        ],
      ),
    );
  }
}

// ── H-17 · SQL injection play ───────────────────────────────────────────

class _SqliPlay extends StatefulWidget {
  final SimInfo sim;
  final Difficulty difficulty;
  final VoidCallback onExit;
  final ValueChanged<SimResult> onFinish;
  const _SqliPlay({
    required this.sim,
    required this.difficulty,
    required this.onExit,
    required this.onFinish,
  });

  @override
  State<_SqliPlay> createState() => _SqliPlayState();
}

class _SqliPlayState extends State<_SqliPlay> {
  final _payload = TextEditingController(text: "' OR 1=1 --");

  @override
  void dispose() {
    _payload.dispose();
    super.dispose();
  }

  String get _vulnerableQuery =>
      "SELECT * FROM users\nWHERE email = '${_payload.text}'\n  AND password = '';";

  void _compare() {
    widget.onFinish(
      SimResult(
        sim: widget.sim.key,
        correct: true,
        score: 100,
        answers: {'compared': true},
        headline: 'Input divalidasi. Query protected tetap berparameter.',
        detail:
            'Payload mengubah teks query rentan, tetapi query protected memakai placeholder. Database memperlakukan seluruh input sebagai nilai, bukan perintah.',
        insights: widget.sim.insights,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final wide = MediaQuery.sizeOf(context).width > 720;

    final vulnerable = CodeBox(title: 'Query vulnerable', code: _vulnerableQuery);
    final safe = CodeBox(
      title: 'Query protected',
      safe: true,
      code: 'SELECT * FROM users\nWHERE email = ?\n  AND password = ?;',
    );

    return _PlayShell(
      chip: 'H-17 · SQL INJECTION',
      status: '${widget.difficulty.label} · LEVEL 1/1',
      onExit: widget.onExit,
      action: ClayButton(
        'BANDINGKAN QUERY',
        block: true,
        variant: ClayButtonVariant.cta,
        onPressed: _compare,
      ),
      children: [
        Text('FORM LOGIN DUMMY', style: AppText.label(10, c.muted)),
        const SizedBox(height: S.xs),
        ClayField(
          label: 'Email',
          controller: _payload,
          onChanged: (_) => setState(() {}),
          helper: 'Nilai ini hanya mengubah teks query di bawah. Tidak ada yang dikirim ke server.',
        ),
        const SizedBox(height: S.sm),
        Wrap(
          spacing: S.xs,
          runSpacing: S.xs,
          children: [
            for (final preset in ["' OR 1=1 --", "admin'--", "' UNION SELECT NULL--"])
              ClayFilter(
                label: preset,
                selected: _payload.text == preset,
                onTap: () => setState(() => _payload.text = preset),
              ),
          ],
        ),
        const SizedBox(height: S.md),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: vulnerable),
              const SizedBox(width: S.sm),
              Expanded(child: safe),
            ],
          )
        else ...[
          vulnerable,
          const SizedBox(height: S.sm),
          safe,
        ],
        const SizedBox(height: S.xs),
        Text('Query di layar ini teks statis. Tidak ada eksekusi SQL nyata.', style: AppText.label(9, c.muted)),
      ],
    );
  }
}

// ── H-20 · Auth attack play ─────────────────────────────────────────────

class _AuthPlay extends StatefulWidget {
  final SimInfo sim;
  final Difficulty difficulty;
  final VoidCallback onExit;
  final ValueChanged<SimResult> onFinish;
  const _AuthPlay({
    required this.sim,
    required this.difficulty,
    required this.onExit,
    required this.onFinish,
  });

  @override
  State<_AuthPlay> createState() => _AuthPlayState();
}

class _AuthPlayState extends State<_AuthPlay> {
  int _step = 0;

  static const _steps = [
    ('Login normal', 'Pengguna memasukkan password yang benar. Server membuat sesi baru dan menerbitkan token.', '01 · SESI DIBUAT'),
    ('Attacker bypass', 'Penyerang memakai password yang sama dari daftar bocor. Tanpa verifikasi kedua, login lolos.', '02 · BYPASS BERHASIL'),
    ('MFA block', 'Server meminta kode dari aplikasi authenticator. Penyerang tidak punya kode itu, jadi akses ditolak.', '03 · MFA MENAHAN'),
    ('Session hijack attempt', 'Penyerang mencoba memakai cookie sesi lama. Token sudah dirotasi saat login, jadi permintaan ditolak.', '04 · TOKEN DITOLAK'),
    ('Defense active', 'Token lama dicabut, sesi baru terikat perangkat, dan permintaan mencurigakan tercatat di log.', '05 · SESI AMAN'),
  ];

  void _next() {
    if (_step >= _steps.length - 1) {
      widget.onFinish(
        SimResult(
          sim: widget.sim.key,
          correct: true,
          score: 80,
          answers: {'steps_completed': _step + 1},
          headline: 'MFA berhasil memblokir unauthorized access.',
          detail:
              'Password yang bocor saja tidak cukup. Kode authenticator menahan langkah kedua, dan rotasi token membuat sesi lama tidak bisa dipakai ulang.',
          insights: widget.sim.insights,
        ),
      );
      return;
    }
    setState(() => _step++);
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final wide = MediaQuery.sizeOf(context).width > 720;
    final done = _step >= _steps.length - 1;

    final flow = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ALUR SERANGAN', style: AppText.label(10, c.muted)),
        const SizedBox(height: S.xs),
        for (var i = 0; i <= _step; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: S.xs),
            child: Container(
              padding: const EdgeInsets.all(S.sm),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(
                  color: i == _step ? Clay.accentDeep : c.line,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(R.inset),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((i + 1).toString().padLeft(2, '0'), style: AppText.label(11, c.signal)),
                  const SizedBox(width: S.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_steps[i].$1, style: AppText.body(13, c.ink, weight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(_steps[i].$2, style: AppText.body(12.5, c.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    final status = ClayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('STATUS PERTAHANAN', style: AppText.label(10, c.muted)),
          const SizedBox(height: S.xs),
          Text(_steps[_step].$3, style: AppText.label(14, c.ink)),
          const SizedBox(height: S.sm),
          ClayDivider(),
          const SizedBox(height: S.xs),
          _kv(context, 'MFA', _step >= 2 ? 'AKTIF' : 'BELUM DIMINTA'),
          _kv(context, 'Rotasi token', _step >= 3 ? 'AKTIF' : 'BELUM AKTIF'),
          _kv(context, 'Sesi lama', _step >= 4 ? 'DICABUT' : 'AKTIF'),
          const SizedBox(height: S.sm),
          Text(
            'Panel ini hanya menampilkan status alur. Tidak ada token atau cookie sungguhan yang dibuat.',
            style: AppText.body(12, c.muted),
          ),
        ],
      ),
    );

    return _PlayShell(
      chip: 'H-20 · AUTH ATTACK',
      status: '${widget.difficulty.label} · LANGKAH ${_step + 1}/5',
      onExit: widget.onExit,
      action: ClayButton(
        done ? 'LIHAT HASIL' : 'LANJUT',
        block: true,
        variant: ClayButtonVariant.cta,
        onPressed: _next,
      ),
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: flow),
              const SizedBox(width: S.sm),
              Expanded(child: status),
            ],
          )
        else ...[
          flow,
          const SizedBox(height: S.sm),
          status,
        ],
      ],
    );
  }

  Widget _kv(BuildContext context, String key, String value) {
    final c = Clay.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(child: Text(key.toUpperCase(), style: AppText.label(9, c.muted))),
          Text(value, style: AppText.label(9, c.ink)),
        ],
      ),
    );
  }
}
