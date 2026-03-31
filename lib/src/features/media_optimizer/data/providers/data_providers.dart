import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../datasources/ffmpeg_local_data_source.dart';
import '../datasources/file_system_data_source.dart';
import '../repositories/media_repository_impl.dart';
import '../../domain/repositories/i_media_repository.dart';

part 'data_providers.g.dart';

/// Provider for [FFmpegLocalDataSource].
/// Creates a singleton instance for FFmpeg operations.
@riverpod
FFmpegLocalDataSource ffmpegLocalDataSource(Ref ref) {
  return FFmpegLocalDataSource();
}

/// Provider for [FileSystemDataSource].
/// Creates a singleton instance for file system operations.
@riverpod
FileSystemDataSource fileSystemDataSource(Ref ref) {
  return FileSystemDataSource();
}

/// Provider for [IMediaRepository].
/// Injects data sources and creates the repository implementation.
@riverpod
IMediaRepository mediaRepository(Ref ref) {
  return MediaRepositoryImpl(
    ffmpegDataSource: ref.watch(ffmpegLocalDataSourceProvider),
    fileSystemDataSource: ref.watch(fileSystemDataSourceProvider),
  );
}
