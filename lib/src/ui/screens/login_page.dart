import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/controllers/auth_controller.dart';
import '../widgets/clay_widgets.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _identifierError;
  String? _passwordError;
  String? _formMessage;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final identifier = _identifier.text.trim();
    final password = _password.text;
    setState(() {
      _identifierError =
          identifier.isEmpty ? 'Email atau callsign wajib diisi.' : null;
      _passwordError = password.isEmpty
          ? 'Password wajib diisi.'
          : (password.length < 8 ? 'Password minimal 8 karakter.' : null);
      _formMessage = null;
    });
    if (_identifierError != null || _passwordError != null) return;

    setState(() => _loading = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(identifier, password);
      // Router mengarahkan ke /home setelah state menjadi Authenticated.
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _identifierError = error.fieldErrors['identifier'];
        _passwordError = error.fieldErrors['password'];
        _formMessage = error.message;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final authState = ref.watch(authControllerProvider).value;
    final message = _formMessage ??
        (authState is AuthUnauthenticated ? authState.message : null);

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
            label: 'Email atau callsign',
            controller: _identifier,
            hint: 'nama@kampus.ac.id atau CALLSIGN',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            helper: 'Satu akun untuk web dan mobile.',
            error: _identifierError,
          ),
          const SizedBox(height: S.md),
          ClayField(
            label: 'Password',
            controller: _password,
            hint: '8 karakter atau lebih',
            obscure: _obscure,
            textInputAction: TextInputAction.done,
            helper: 'Minimal 8 karakter.',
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
          if (message != null) ...[
            const SizedBox(height: S.sm),
            Text(message.toUpperCase(), style: AppText.label(10, c.dangerText)),
          ],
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
          Text('Sesi tersimpan di perangkat ini. Login ulang diminta bila sesi berakhir', style: AppText.label(9, c.muted)),
        ],
      ),
    );
  }
}
