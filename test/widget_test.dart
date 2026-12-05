import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:majelis_taklim_raudhatul_jannah/main.dart';

void main() {
  testWidgets('Raudhatul Jannah App smoke test', (WidgetTester tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.runAsync(() async {
      await tester.pumpWidget(const ProviderScope(child: RaudhatulJannahApp()));
    });

    expect(find.text("MAJELIS TA'LIM"), findsOneWidget);
  });
}
