// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Controller for orchestrating media file processing.

@ProviderFor(MediaController)
final mediaControllerProvider = MediaControllerProvider._();

/// Controller for orchestrating media file processing.
final class MediaControllerProvider
    extends $AsyncNotifierProvider<MediaController, void> {
  /// Controller for orchestrating media file processing.
  MediaControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaControllerHash();

  @$internal
  @override
  MediaController create() => MediaController();
}

String _$mediaControllerHash() => r'4e5880ea9948170eddff639a8591ea4d7df88978';

/// Controller for orchestrating media file processing.

abstract class _$MediaController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
