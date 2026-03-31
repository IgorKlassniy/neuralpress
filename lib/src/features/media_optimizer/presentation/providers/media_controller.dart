import 'package:path/path.dart' as path;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/entities/media_file.dart';
import '../../data/providers/data_providers.dart';
import 'logs_provider.dart';
import 'settings_provider.dart';
import 'file_queue_provider.dart';

part 'media_controller.g.dart';

/// Controller for orchestrating media file processing.
@riverpod
class MediaController extends _$MediaController {
  bool _isCancelled = false;

  @override
  Future<void> build() async {
    // Initial state is AsyncData(null)
    _isCancelled = false;
    return;
  }

  /// Cancels the current processing operation.
  /// Pending files will be marked as cancelled, and no new files will be processed.
  void cancelProcessing() {
    _isCancelled = true;
    final logNotifier = ref.read(logProvider.notifier);
    logNotifier.addLog('Processing cancelled by user');
    
    // Mark all pending files as cancelled
    final queueNotifier = ref.read(fileQueueProvider.notifier);
    final queue = ref.read(fileQueueProvider);
    for (final file in queue) {
      if (file.status == MediaFileStatus.pending) {
        queueNotifier.updateFileStatus(
          file.id,
          MediaFileStatus.failed,
          errorMessage: 'Cancelled',
        );
      }
    }
    
    state = const AsyncData(null);
  }

  /// Processes a list of file paths.
  /// Determines file type (video/image) and calls appropriate repository method.
  Future<void> processFiles(List<String> filePaths) async {
    // Reset cancellation flag when starting new processing
    _isCancelled = false;
    final repository = ref.read(mediaRepositoryProvider);
    final configAsync = ref.read(processingConfigProvider);
    final logNotifier = ref.read(logProvider.notifier);

    // Get config from async value
    final config = await configAsync.when(
      data: (config) => Future.value(config),
      loading: () => Future.error('Settings are still loading'),
      error: (error, stack) => Future.error(error),
    );

    // Validate output directory
    if (config.outputDir == null || config.outputDir!.isEmpty) {
      logNotifier.addLog('Error: Output directory not set. Please select an output directory in settings.');
      state = AsyncError(
        'Output directory not set',
        StackTrace.current,
      );
      return;
    }

    // Filter files by supported extensions
    final allExtensions = [
      ...supportedVideoExtensions,
      ...supportedImageExtensions,
    ];
    final validFiles = filePaths.where((filePath) {
      final extension = path.extension(filePath).toLowerCase();
      return allExtensions.contains(extension);
    }).toList();

    if (validFiles.isEmpty) {
      logNotifier.addLog('Error: No supported files found. Supported formats: ${allExtensions.join(", ")}');
      state = AsyncError(
        'No supported files',
        StackTrace.current,
      );
      return;
    }

    // Deduplicate files - remove duplicates based on file path
    final uniqueFiles = validFiles.toSet().toList();
    if (uniqueFiles.length < validFiles.length) {
      final duplicateCount = validFiles.length - uniqueFiles.length;
      logNotifier.addLog('Removed $duplicateCount duplicate file(s) from queue');
    }

    // Add files to queue
    final queueNotifier = ref.read(fileQueueProvider.notifier);
    queueNotifier.addFiles(uniqueFiles);

    state = const AsyncLoading();

    logNotifier.addLog('Starting processing for ${validFiles.length} file(s)...');

    final processedFiles = <MediaFile>[];
    int successCount = 0;
    int errorCount = 0;

    // Process each file
    for (final filePath in validFiles) {
      // Check for cancellation before processing each file
      if (_isCancelled) {
        logNotifier.addLog('Processing cancelled. Stopping...');
        break;
      }

      final filename = path.basename(filePath);
      final extension = path.extension(filePath).toLowerCase();

      logNotifier.addLog('Processing $filename...');

      try {
        // Determine file type
        final isVideo = supportedVideoExtensions.contains(extension);
        final isImage = supportedImageExtensions.contains(extension);

        if (!isVideo && !isImage) {
          logNotifier.addLog('Error: Unsupported file type: $filename');
          errorCount++;
          continue;
        }

        // Update queue status to processing
        queueNotifier.updateFileStatus(filename, MediaFileStatus.processing);

        // Create MediaFile entity
        final mediaFile = MediaFile(
          id: filename, // Use filename as ID for manifest matching
          path: filePath,
          status: MediaFileStatus.processing,
        );

        // Process based on type
        if (isVideo) {
          final result = await repository.compressVideo(mediaFile, config);
          result.fold(
            (failure) {
              logNotifier.addLog('Error processing $filename: ${failure.message}');
              if (failure is FFmpegFailure && failure.stderr != null && failure.stderr!.isNotEmpty) {
                // Split stderr into lines and log each line
                final stderrLines = failure.stderr!.split('\n').where((line) => line.trim().isNotEmpty).take(5);
                for (final line in stderrLines) {
                  logNotifier.addLog('  → $line');
                }
              }
              queueNotifier.updateFileStatus(
                filename,
                MediaFileStatus.failed,
                errorMessage: failure.message,
              );
              errorCount++;
            },
            (updatedFile) {
              logNotifier.addLog('Success: $filename compressed');
              final outputPath = updatedFile.outputVideoPath ?? updatedFile.outputImagePath;
              queueNotifier.updateFileStatus(
                filename,
                MediaFileStatus.completed,
                outputPath: outputPath,
              );
              processedFiles.add(updatedFile);
              successCount++;
            },
          );
        } else if (isImage) {
          final result = await repository.compressImage(mediaFile, config);
          result.fold(
            (failure) {
              logNotifier.addLog('Error processing $filename: ${failure.message}');
              if (failure is FFmpegFailure && failure.stderr != null && failure.stderr!.isNotEmpty) {
                // Split stderr into lines and log each line
                final stderrLines = failure.stderr!.split('\n').where((line) => line.trim().isNotEmpty).take(5);
                for (final line in stderrLines) {
                  logNotifier.addLog('  → $line');
                }
              }
              queueNotifier.updateFileStatus(
                filename,
                MediaFileStatus.failed,
                errorMessage: failure.message,
              );
              errorCount++;
            },
            (updatedFile) {
              logNotifier.addLog('Success: $filename converted to WebP');
              final outputPath = updatedFile.outputVideoPath ?? updatedFile.outputImagePath;
              queueNotifier.updateFileStatus(
                filename,
                MediaFileStatus.completed,
                outputPath: outputPath,
              );
              processedFiles.add(updatedFile);
              successCount++;
            },
          );
        }
      } catch (e) {
        logNotifier.addLog('Unexpected error processing $filename: ${e.toString()}');
        errorCount++;
      }
    }

    // Final status
    if (_isCancelled) {
      logNotifier.addLog(
        'Processing cancelled: $successCount succeeded, $errorCount failed',
      );
    } else {
      logNotifier.addLog(
        'Processing complete: $successCount succeeded, $errorCount failed',
      );
    }

    state = const AsyncData(null);
  }
}
