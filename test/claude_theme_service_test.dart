import 'dart:io';
import 'dart:ui';

import 'package:clio/core/services/claude_theme_service.dart';
import 'package:clio/core/theme/app_colors.dart';
import 'package:clio/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = ClaudeThemeService();
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('clio_theme'));
  tearDown(() => dir.deleteSync(recursive: true));

  void save(String theme) =>
      File('${dir.path}/settings.json').writeAsStringSync('{"theme":"$theme"}');

  test('defaults to dark without settings', () {
    expect(service.readBrightness(dir.path), Brightness.dark);
  });

  test('maps each built-in theme', () {
    const expected = {
      'dark': Brightness.dark,
      'dark-daltonized': Brightness.dark,
      'dark-ansi': Brightness.dark,
      'light': Brightness.light,
      'light-daltonized': Brightness.light,
      'light-ansi': Brightness.light,
      'auto': null,
    };
    for (final entry in expected.entries) {
      save(entry.key);
      expect(service.readBrightness(dir.path), entry.value, reason: entry.key);
    }
  });

  test('follows a custom theme base', () {
    Directory('${dir.path}/themes').createSync();
    File('${dir.path}/themes/mine.json').writeAsStringSync('{"base":"light"}');
    save('custom:mine');
    expect(service.readBrightness(dir.path), Brightness.light);
  });

  test('builds both palettes', () {
    expect(
      AppTheme.of(Brightness.light).extension<AppColors>(),
      AppColors.light,
    );
    expect(AppTheme.of(Brightness.dark).extension<AppColors>(), AppColors.dark);
  });
}
