import 'dart:convert';
import 'dart:io';
import 'dart:ui';

class ClaudeThemeService {
  const ClaudeThemeService();

  /// The brightness of the `/theme` saved in [configDir], or null when it is
  /// `auto` and so follows the system. Claude defaults to dark.
  Brightness? readBrightness(String configDir) {
    var name = _readString('$configDir/settings.json', 'theme') ?? 'dark';
    if (name.startsWith('custom:')) {
      final slug = name.substring('custom:'.length);
      name = _readString('$configDir/themes/$slug.json', 'base') ?? 'dark';
    }
    if (name == 'auto') return null;
    return name.startsWith('light') ? Brightness.light : Brightness.dark;
  }

  String? _readString(String path, String key) {
    try {
      final json = jsonDecode(File(path).readAsStringSync());
      final value = (json as Map<String, dynamic>)[key];
      return value is String ? value : null;
    } catch (_) {
      return null;
    }
  }
}
