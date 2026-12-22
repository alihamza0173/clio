// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'terminal_font_size.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TerminalFontSize)
final terminalFontSizeProvider = TerminalFontSizeProvider._();

final class TerminalFontSizeProvider
    extends $NotifierProvider<TerminalFontSize, int> {
  TerminalFontSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'terminalFontSizeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$terminalFontSizeHash();

  @$internal
  @override
  TerminalFontSize create() => TerminalFontSize();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$terminalFontSizeHash() => r'99d43967b10982ee882d489025024999e0a7296e';

abstract class _$TerminalFontSize extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
