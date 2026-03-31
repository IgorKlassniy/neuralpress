// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for [FFmpegLocalDataSource].
/// Creates a singleton instance for FFmpeg operations.

@ProviderFor(ffmpegLocalDataSource)
final ffmpegLocalDataSourceProvider = FfmpegLocalDataSourceProvider._();

/// Provider for [FFmpegLocalDataSource].
/// Creates a singleton instance for FFmpeg operations.

final class FfmpegLocalDataSourceProvider
    extends
        $FunctionalProvider<
          FFmpegLocalDataSource,
          FFmpegLocalDataSource,
          FFmpegLocalDataSource
        >
    with $Provider<FFmpegLocalDataSource> {
  /// Provider for [FFmpegLocalDataSource].
  /// Creates a singleton instance for FFmpeg operations.
  FfmpegLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ffmpegLocalDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ffmpegLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<FFmpegLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FFmpegLocalDataSource create(Ref ref) {
    return ffmpegLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FFmpegLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FFmpegLocalDataSource>(value),
    );
  }
}

String _$ffmpegLocalDataSourceHash() =>
    r'1056a069f41dd8c0e4f281eff85648a74363588e';

/// Provider for [FileSystemDataSource].
/// Creates a singleton instance for file system operations.

@ProviderFor(fileSystemDataSource)
final fileSystemDataSourceProvider = FileSystemDataSourceProvider._();

/// Provider for [FileSystemDataSource].
/// Creates a singleton instance for file system operations.

final class FileSystemDataSourceProvider
    extends
        $FunctionalProvider<
          FileSystemDataSource,
          FileSystemDataSource,
          FileSystemDataSource
        >
    with $Provider<FileSystemDataSource> {
  /// Provider for [FileSystemDataSource].
  /// Creates a singleton instance for file system operations.
  FileSystemDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileSystemDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileSystemDataSourceHash();

  @$internal
  @override
  $ProviderElement<FileSystemDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FileSystemDataSource create(Ref ref) {
    return fileSystemDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileSystemDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileSystemDataSource>(value),
    );
  }
}

String _$fileSystemDataSourceHash() =>
    r'171d7e7ba4d4c71066c2630b2da9ef3ca3d7cd3e';

/// Provider for [IMediaRepository].
/// Injects data sources and creates the repository implementation.

@ProviderFor(mediaRepository)
final mediaRepositoryProvider = MediaRepositoryProvider._();

/// Provider for [IMediaRepository].
/// Injects data sources and creates the repository implementation.

final class MediaRepositoryProvider
    extends
        $FunctionalProvider<
          IMediaRepository,
          IMediaRepository,
          IMediaRepository
        >
    with $Provider<IMediaRepository> {
  /// Provider for [IMediaRepository].
  /// Injects data sources and creates the repository implementation.
  MediaRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaRepositoryHash();

  @$internal
  @override
  $ProviderElement<IMediaRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IMediaRepository create(Ref ref) {
    return mediaRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IMediaRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IMediaRepository>(value),
    );
  }
}

String _$mediaRepositoryHash() => r'16086ec1989072d42504ae37014e11df2f930f62';
