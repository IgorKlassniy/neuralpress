// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_queue_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for managing the file processing queue

@ProviderFor(FileQueue)
final fileQueueProvider = FileQueueProvider._();

/// Provider for managing the file processing queue
final class FileQueueProvider
    extends $NotifierProvider<FileQueue, List<QueuedFile>> {
  /// Provider for managing the file processing queue
  FileQueueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileQueueProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileQueueHash();

  @$internal
  @override
  FileQueue create() => FileQueue();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<QueuedFile> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<QueuedFile>>(value),
    );
  }
}

String _$fileQueueHash() => r'ce7b55d12281db6585f9bf273298b64c33b5de9c';

/// Provider for managing the file processing queue

abstract class _$FileQueue extends $Notifier<List<QueuedFile>> {
  List<QueuedFile> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<QueuedFile>, List<QueuedFile>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<QueuedFile>, List<QueuedFile>>,
              List<QueuedFile>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
