// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Notifier for managing processing configuration settings.

@ProviderFor(ProcessingConfigNotifier)
final processingConfigProvider = ProcessingConfigNotifierProvider._();

/// Notifier for managing processing configuration settings.
final class ProcessingConfigNotifierProvider
    extends $AsyncNotifierProvider<ProcessingConfigNotifier, ProcessingConfig> {
  /// Notifier for managing processing configuration settings.
  ProcessingConfigNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'processingConfigProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$processingConfigNotifierHash();

  @$internal
  @override
  ProcessingConfigNotifier create() => ProcessingConfigNotifier();
}

String _$processingConfigNotifierHash() =>
    r'fa864bf5935ab330a0c7d29455645924c4705574';

/// Notifier for managing processing configuration settings.

abstract class _$ProcessingConfigNotifier
    extends $AsyncNotifier<ProcessingConfig> {
  FutureOr<ProcessingConfig> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ProcessingConfig>, ProcessingConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProcessingConfig>, ProcessingConfig>,
              AsyncValue<ProcessingConfig>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
