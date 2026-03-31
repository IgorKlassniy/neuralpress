/// Custom exception for FFmpeg processing errors.
class FFmpegException implements Exception {
  /// Error message describing what went wrong.
  final String message;

  /// Standard error output from FFmpeg (if available).
  final String? stderr;

  const FFmpegException({
    required this.message,
    this.stderr,
  });

  @override
  String toString() {
    if (stderr != null && stderr!.isNotEmpty) {
      return 'FFmpegException: $message\nStderr: $stderr';
    }
    return 'FFmpegException: $message';
  }
}

/// Custom exception for file system operations.
class FileSystemException implements Exception {
  /// Error message describing what went wrong.
  final String message;

  /// Path to the file or directory that caused the error (if available).
  final String? path;

  const FileSystemException({
    required this.message,
    this.path,
  });

  @override
  String toString() {
    if (path != null) {
      return 'FileSystemException: $message\nPath: $path';
    }
    return 'FileSystemException: $message';
  }
}

/// Custom exception for manifest (JSON) operations.
class ManifestException implements Exception {
  /// Error message describing what went wrong.
  final String message;

  /// Path to the manifest file that caused the error (if available).
  final String? manifestPath;

  const ManifestException({
    required this.message,
    this.manifestPath,
  });

  @override
  String toString() {
    if (manifestPath != null) {
      return 'ManifestException: $message\nManifest Path: $manifestPath';
    }
    return 'ManifestException: $message';
  }
}
