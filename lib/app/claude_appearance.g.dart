// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'claude_appearance.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Follows the `/theme` of the account behind the visible session, so the app
/// chrome always matches the colors claude is painting with.

@ProviderFor(ClaudeAppearance)
final claudeAppearanceProvider = ClaudeAppearanceProvider._();

/// Follows the `/theme` of the account behind the visible session, so the app
/// chrome always matches the colors claude is painting with.
final class ClaudeAppearanceProvider
    extends $NotifierProvider<ClaudeAppearance, Brightness> {
  /// Follows the `/theme` of the account behind the visible session, so the app
  /// chrome always matches the colors claude is painting with.
  ClaudeAppearanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'claudeAppearanceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$claudeAppearanceHash();

  @$internal
  @override
  ClaudeAppearance create() => ClaudeAppearance();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Brightness value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Brightness>(value),
    );
  }
}

String _$claudeAppearanceHash() => r'8f970e545d620a0e49e457e25c2a6f1c53a26243';

/// Follows the `/theme` of the account behind the visible session, so the app
/// chrome always matches the colors claude is painting with.

abstract class _$ClaudeAppearance extends $Notifier<Brightness> {
  Brightness build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Brightness, Brightness>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Brightness, Brightness>,
              Brightness,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
