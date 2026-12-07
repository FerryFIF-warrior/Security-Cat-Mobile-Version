import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../widgets/clay_widgets.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _formMessage;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _nameError = _name.text.trim().length < 2 ? 'Nama minimal 2 karakter.' : null;
      _emailError = !_email.text.contains('@') || !_email.text.contains('.')
          ? 'Format email belum benar.'
          : null;
      _passwordError = _password.text.length < 8 ? 'Password minimal 8 karakter.' : null;
      _confirmError = _confirm.text != _password.text ? 'Konfirmasi password belum sama.' : null;
      _formMessage = null;
    });
    if ([_nameError, _emailError, _passwordError, _confirmError].any((e) => e != null)) {
      return;
    }

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;

    await Store.saveToken('demo-sanctum-token');
    ref.read(appStateProvider.notifier).setUser(
      name: _name.text.trim(),
      email: _email.text.trim(),
    );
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
            label: 'Nama',
            controller: _name,
            hint: 'Nama panggilan',
            textInputAction: TextInputAction.next,
            error: _nameError,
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
