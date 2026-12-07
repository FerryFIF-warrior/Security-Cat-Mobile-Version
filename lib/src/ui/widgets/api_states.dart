import 'package:flutter/material.dart';

import '../../core/theme/clay.dart';
import 'clay_widgets.dart';

/// State loading/error yang sama untuk semua layar yang memanggil API.
class ApiLoading extends StatelessWidget {
  const ApiLoading({super.key, this.label = 'Memuat data...'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: S.lg),
      child: Column(
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: S.sm),
          Text(label.toUpperCase(), style: AppText.label(9, c.muted)),
        ],
      ),
    );
  }
}

class ApiError extends StatelessWidget {
  const ApiError({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    title: 'Data belum bisa dimuat, Hero.',
    body: message,
    action: ClayButton(
      'COBA LAGI',
      compact: true,
      showSuffix: false,
      prefix: '<',
      variant: ClayButtonVariant.ghost,
      onPressed: onRetry,
    ),
  );
}
