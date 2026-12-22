import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/core_providers.dart';

part 'sidebar_visibility.g.dart';

@riverpod
class SidebarVisible extends _$SidebarVisible {
  @override
  bool build() =>
      ref
          .read(storageServiceProvider)
          .getString(AppConstants.sidebarVisibleStorageKey) !=
      'false';

  void toggle() {
    state = !state;
    ref
        .read(storageServiceProvider)
        .setString(AppConstants.sidebarVisibleStorageKey, '$state');
  }
}
