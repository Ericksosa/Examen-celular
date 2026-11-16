// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sheet_scan_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sheetScanService)
final sheetScanServiceProvider = SheetScanServiceProvider._();

final class SheetScanServiceProvider
    extends
        $FunctionalProvider<
          SheetScanService,
          SheetScanService,
          SheetScanService
        >
    with $Provider<SheetScanService> {
  SheetScanServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sheetScanServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sheetScanServiceHash();

  @$internal
  @override
  $ProviderElement<SheetScanService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SheetScanService create(Ref ref) {
    return sheetScanService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SheetScanService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SheetScanService>(value),
    );
  }
}

String _$sheetScanServiceHash() => r'1cfa74a84a71b554a4858c8bd13415d4abd3e33a';
