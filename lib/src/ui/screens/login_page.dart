import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../widgets/clay_widgets.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _emailError;
  String? _passwordError;
  String? _formMessage;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    final demoFail = password == 'salah';
    setState(() {
      _emailError = !email.contains('@') || !email.contains('.')
          ? 'Format email belum benar.'
          : null;
      _passwordError = !demoFail && password.length < 8
          ? 'Password minimal 8 karakter.'
          : null;
      _formMessage = null;
    });
    if (_emailError != null || _passwordError != null) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    if (demoFail) {
      setState(() {
        _loading = false;
        _formMessage = 'Email atau password salah. Coba lagi.';
      });
      return;
    }

    await Store.saveToken('demo-sanctum-token');
    ref.read(appStateProvider.notifier).setUser(email: email);
    authGate.set(true);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return ClayScaffold(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: S.gutter, vertical: S.md),
        children: [
          Row(
            children: [
              const ClayChip('WELCOME, HERO.'),
              const Spacer(),
              Mascot(Mascots.greeting, width: 42, height: 38),
            ],
          ),
          const SizedBox(height: S.lg),
          Text(
            'MASUK',
            style: AppText.display(23, c.ink).copyWith(
              shadows: [
                Shadow(color: Clay.accent.withValues(alpha: .28), blurRadius: 26, offset: const Offset(0, 4)),
              ],
            ),
          ),
          const SizedBox(height: S.sm),
          Text(
            'Masuk dengan akun Security Cat kamu. Progres belajar tetap sinkron dengan versi web.',
            style: AppText.body(14, c.muted),
          ),
          const SizedBox(height: S.lg),
          ClayField(
            label: 'Alamat email',
            controller: _email,
            hint: 'nama@kampus.ac.id',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            helper: 'Email kampus yang terdaftar di web.',
            error: _emailError,
          ),
          const SizedBox(height: S.md),
          ClayField(
            label: 'Password',
            controller: _password,
            hint: '8 karakter atau lebih',
            obscure: _obscure,
            textInputAction: TextInputAction.done,
            helper: 'Token akses 15 menit, refresh token 7 hari.',
            error: _passwordError,
            trailing: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: PixelIcon(PixelSprites.eye, size: 18, color: c.muted),
              tooltip: _obscure ? 'Tampilkan password' : 'Sembunyikan password',
            ),
          ),
          const SizedBox(height: S.lg),
          ClayButton(
            'MASUK',
            block: true,
            loading: _loading,
            onPressed: _loading ? null : _submit,
          ),
          if (_formMessage != null) ...[
            const SizedBox(height: S.sm),
            Text(_formMessage!.toUpperCase(), style: AppText.label(10, c.dangerText)),
          ],
          const SizedBox(height: S.xs),
          Text(
            'Demo prototipe: password "salah" memicu error kredensial dari server.',
            style: AppText.label(9, c.muted),
          ),
          const SizedBox(height: S.lg),
          const ClayDivider(ornament: '◆'),
          const SizedBox(height: S.lg),
          ClayButton(
            'DAFTAR',
            variant: ClayButtonVariant.ghost,
            block: true,
            onPressed: () => context.go('/register'),
          ),
          const SizedBox(height: S.lg),
          Text('Sesi berakhir setelah 7 hari · Login biometrik tidak disediakan', style: AppText.label(9, c.muted)),
        ],
      ),
    );
  }
}
