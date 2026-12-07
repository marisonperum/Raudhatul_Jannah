import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:majelis_taklim_raudhatul_jannah/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Raudhatul Jannah themes', () {
    test('light and dark themes share the premium component system', () {
      final light = AppTheme.lightTheme();
      final dark = AppTheme.darkTheme();

      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.appBarTheme.backgroundColor, RaudhatulJannahTheme.bgLight);
      expect(dark.appBarTheme.backgroundColor, RaudhatulJannahTheme.bgDark);
      expect(light.inputDecorationTheme.filled, isTrue);
      expect(dark.inputDecorationTheme.filled, isTrue);
      expect(light.dialogTheme.shape, isA<RoundedRectangleBorder>());
      expect(dark.dialogTheme.shape, isA<RoundedRectangleBorder>());
      expect(light.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(dark.snackBarTheme.behavior, SnackBarBehavior.floating);
      expect(light.bottomSheetTheme.showDragHandle, isTrue);
      expect(dark.bottomSheetTheme.showDragHandle, isTrue);
    });
  });
}
