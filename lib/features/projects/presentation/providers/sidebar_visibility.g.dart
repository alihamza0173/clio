// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sidebar_visibility.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SidebarVisible)
final sidebarVisibleProvider = SidebarVisibleProvider._();

final class SidebarVisibleProvider
    extends $NotifierProvider<SidebarVisible, bool> {
  SidebarVisibleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sidebarVisibleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sidebarVisibleHash();

  @$internal
  @override
  SidebarVisible create() => SidebarVisible();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sidebarVisibleHash() => r'f0785a1f2e8b008b761319aee9a8c2ebf330f9f5';

abstract class _$SidebarVisible extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
