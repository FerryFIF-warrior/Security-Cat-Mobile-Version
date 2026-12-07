import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/controllers/auth_controller.dart';
import '../widgets/clay_widgets.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _callsign = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _ethics = false;
  String? _callsignError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _ethicsError;
  String? _formMessage;

  @override
  void dispose() {
    _callsign.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final callsign = _callsign.text.trim();
    setState(() {
      _callsignError = RegExp(r'^[A-Za-z0-9_-]{3,30}$').hasMatch(callsign)
          ? null
          : 'Callsign 3–30 karakter: huruf, angka, - atau _';
      _emailError = !_email.text.contains('@') || !_email.text.contains('.')
          ? 'Format email belum benar.'
          : null;
      _passwordError = _password.text.length < 8 ? 'Password minimal 8 karakter.' : null;
      _confirmError = _confirm.text != _password.text ? 'Konfirmasi password belum sama.' : null;
      _ethicsError = _ethics ? null : 'Centang janji etika dulu.';
      _formMessage = null;
    });
    if ([_callsignError, _emailError, _passwordError, _confirmError, _ethicsError]
        .any((e) => e != null)) {
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(authControllerProvider.notifier).register(
            callsign: callsign,
            email: _email.text.trim(),
            password: _password.text,
            passwordConfirmation: _confirm.text,
          );
      // Router mengarahkan ke /home setelah state menjadi Authenticated.
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _callsignError = error.fieldErrors['callsign'];
        _emailError = error.fieldErrors['email'];
        _passwordError = error.fieldErrors['password'];
        _ethicsError = error.fieldErrors['ethics_pact'];
        _formMessage = error.message;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
              const ClayChip('PLAYER BARU'),
              const Spacer(),
              Mascot(Mascots.energetic, width: 42, height: 38),
            ],
          ),
          const SizedBox(height: S.lg),
          Text('BUAT KARAKTER', style: AppText.head(23, c.ink)),
          const SizedBox(height: S.sm),
          Text(
            'Satu akun untuk web dan mobile. Progres, badge, dan XP tetap sama.',
            style: AppText.body(14, c.muted),
          ),
          const SizedBox(height: S.lg),
          ClayField(
            label: 'Callsign',
            controller: _callsign,
            hint: 'Contoh: NAMA01',
            textInputAction: TextInputAction.next,
            helper: '3–30 karakter: huruf, angka, - atau _',
            error: _callsignError,
          ),
          const SizedBox(height: S.md),
          ClayField(
            label: 'Alamat email',
            controller: _email,
            hint: 'nama@kampus.ac.id',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            error: _emailError,
          ),
          const SizedBox(height: S.md),
          ClayField(
            label: 'Password',
            controller: _password,
            hint: 'Minimal 8 karakter',
            obscure: _obscure,
            textInputAction: TextInputAction.next,
            helper: 'Gunakan campuran huruf dan angka.',
            error: _passwordError,
            trailing: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: PixelIcon(PixelSprites.eye, size: 18, color: c.muted),
            ),
          ),
          const SizedBox(height: S.md),
          ClayField(
            label: 'Konfirmasi password',
            controller: _confirm,
            hint: 'Ulangi password',
            obscure: _obscure,
            textInputAction: TextInputAction.done,
            error: _confirmError,
          ),
          const SizedBox(height: S.md),
          GestureDetector(
            onTap: () => setState(() {
              _ethics = !_ethics;
              if (_ethics) _ethicsError = null;
            }),
            behavior: HitTestBehavior.opaque,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _ethics ? Clay.accent : c.inset,
                    border: Border.all(
                      color: _ethics ? Clay.accentDeep : c.line,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: _ethics
                      ? const Icon(Icons.check, size: 14, color: Clay.accentInk)
                      : null,
                ),
                const SizedBox(width: S.xs),
                Expanded(
                  child: Text(
                    'Saya berjanji memakai ilmu ini untuk bertahan, bukan menyerang.',
                    style: AppText.body(12, c.muted),
                  ),
                ),
              ],
            ),
          ),
          if (_ethicsError != null) ...[
            const SizedBox(height: 6),
            Text(_ethicsError!.toUpperCase(), style: AppText.label(10, c.dangerText)),
          ],
          const SizedBox(height: S.lg),
          ClayButton(
            'CREATE CHARACTER',
            variant: ClayButtonVariant.cta,
            block: true,
            loading: _loading,
            onPressed: _loading ? null : _submit,
          ),
          if (_formMessage != null) ...[
            const SizedBox(height: S.sm),
            Text(_formMessage!.toUpperCase(), style: AppText.label(10, c.dangerText)),
          ],
          const SizedBox(height: S.md),
          Text('Minimal 8 karakter · email hanya bisa diubah dari versi web', style: AppText.label(9, c.muted)),
          const SizedBox(height: S.lg),
          ClayDivider(),
          const SizedBox(height: S.lg),
          ClayButton(
            'SUDAH PUNYA AKUN? LOGIN',
            variant: ClayButtonVariant.ghost,
            block: true,
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
