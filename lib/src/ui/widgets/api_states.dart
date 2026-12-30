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

/// Banner data dari cache saat refresh jaringan gagal (PRD-06).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.cachedAt, this.onRetry});

  final DateTime cachedAt;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final local = cachedAt.toLocal();
    final time =
        '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: S.sm),
      padding: const EdgeInsets.symmetric(horizontal: S.sm, vertical: S.xs),
      decoration: BoxDecoration(
        color: Color.alphaBlend(Clay.danger.withValues(alpha: .1), c.surface),
        border: Border.all(color: Clay.danger, width: 2),
        borderRadius: BorderRadius.circular(R.pill),
      ),
      child: Row(
        children: [
          Mascot(Mascots.alert, width: 26, height: 24),
          const SizedBox(width: S.xs),
          Expanded(
            child: Text(
              'DATA MUNGKIN TIDAK TERBARU · CACHE $time',
              style: AppText.label(9, c.dangerText),
            ),
          ),
          if (onRetry != null)
            GestureDetector(
              onTap: onRetry,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  'COBA LAGI',
                  style: AppText.label(9, c.signal),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
