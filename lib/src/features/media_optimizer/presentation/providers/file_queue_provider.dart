import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/media_file.dart';

part 'file_queue_provider.g.dart';

/// Extended file info for queue display
class QueuedFile {
  final String id;
  final String path;
  final String filename;
  final MediaFileStatus status;
  final int? originalSizeBytes;
  final int? compressedSizeBytes;
  final String? errorMessage;
  final String? outputPath;

  const QueuedFile({
    required this.id,
    required this.path,
    required this.filename,
    this.status = MediaFileStatus.pending,
    this.originalSizeBytes,
    this.compressedSizeBytes,
    this.errorMessage,
    this.outputPath,
  });

  QueuedFile copyWith({
    String? id,
    String? path,
    String? filename,
    MediaFileStatus? status,
    int? originalSizeBytes,
    int? compressedSizeBytes,
    String? errorMessage,
    String? outputPath,
  }) {
    return QueuedFile(
      id: id ?? this.id,
      path: path ?? this.path,
      filename: filename ?? this.filename,
      status: status ?? this.status,
      originalSizeBytes: originalSizeBytes ?? this.originalSizeBytes,
      compressedSizeBytes: compressedSizeBytes ?? this.compressedSizeBytes,
      errorMessage: errorMessage ?? this.errorMessage,
      outputPath: outputPath ?? this.outputPath,
    );
  }

  /// Calculate compression savings percentage
  double? get savingsPercentage {
    if (originalSizeBytes == null || compressedSizeBytes == null) return null;
    if (originalSizeBytes == 0) return null;
    return ((originalSizeBytes! - compressedSizeBytes!) / originalSizeBytes!) * 100;
  }

  /// Format file size for display
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Provider for managing the file processing queue
@riverpod
class FileQueue extends _$FileQueue {
  @override
  List<QueuedFile> build() => [];

  /// Add files to the queue
  /// New files are added to the beginning of the list (displayed on top)
  void addFiles(List<String> filePaths) {
    final newFiles = filePaths.map((filePath) {
      final file = File(filePath);
      final filename = path.basename(filePath);
      final originalSize = file.existsSync() ? file.lengthSync() : null;

      return QueuedFile(
        id: filename,
        path: filePath,
        filename: filename,
        status: MediaFileStatus.pending,
        originalSizeBytes: originalSize,
      );
    }).toList();

    // Add new files to the beginning (newest on top)
    state = [...newFiles, ...state];
  }

  /// Update file status
  void updateFileStatus(String id, MediaFileStatus status, {String? errorMessage, String? outputPath}) {
    state = state.map((file) {
      if (file.id == id) {
        // Get compressed size if output file exists
        int? compressedSize;
        if (outputPath != null) {
          final outputFile = File(outputPath);
          if (outputFile.existsSync()) {
            compressedSize = outputFile.lengthSync();
          }
        }

        return file.copyWith(
          status: status,
          errorMessage: errorMessage,
          outputPath: outputPath,
          compressedSizeBytes: compressedSize,
        );
      }
      return file;
    }).toList();
  }

  /// Clear the queue
  void clear() {
    state = [];
  }

  /// Remove a specific file from the queue
  void removeFile(String id) {
    state = state.where((file) => file.id != id).toList();
  }
}
