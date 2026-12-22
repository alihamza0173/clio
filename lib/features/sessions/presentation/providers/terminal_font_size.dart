import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/core_providers.dart';

part 'terminal_font_size.g.dart';

@riverpod
class TerminalFontSize extends _$TerminalFontSize {
  static const _default = 12;

  @override
  int build() =>
      int.tryParse(
        ref
                .read(storageServiceProvider)
                .getString(AppConstants.terminalFontSizeStorageKey) ??
            '',
      ) ??
      _default;

  /// Grows or shrinks by [delta]; zero restores the default.
  void zoom(int delta) {
    state = delta == 0 ? _default : (state + delta).clamp(10, 20);
    ref
        .read(storageServiceProvider)
        .setString(AppConstants.terminalFontSizeStorageKey, '$state');
  }
}
