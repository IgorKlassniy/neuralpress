import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Base sealed class for all application failures.
/// Uses Freezed for sealed union types with pattern matching support.
@freezed
sealed class Failure with _$Failure {
  /// Failure related to FFmpeg processing operations.
  const factory Failure.ffmpeg({
    required String message,
    String? stderr,
  }) = FFmpegFailure;

  /// Failure related to file system operations.
  const factory Failure.fileSystem({
    required String message,
    String? path,
  }) = FileSystemFailure;

  /// Failure related to manifest (JSON) operations.
  const factory Failure.manifest({
    required String message,
    String? manifestPath,
  }) = ManifestFailure;
}
