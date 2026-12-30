import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/theme/clay.dart';
import 'package:security_cat_mobile/src/ui/widgets/api_states.dart';

void main() {
  testWidgets('StaleBanner menampilkan peringatan data basi dan tombol retry', (
    tester,
  ) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildClayTheme(Brightness.light),
        home: Scaffold(
          body: StaleBanner(
            cachedAt: DateTime.utc(2026, 12, 7, 3, 5),
            onRetry: () => retried++,
          ),
        ),
      ),
    );

    expect(find.textContaining('DATA MUNGKIN TIDAK TERBARU'), findsOneWidget);
    await tester.tap(find.text('COBA LAGI'));
    await tester.pump();
    expect(retried, 1);
  });
}
