import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/entities/media_file.dart';

/// Data source for file system operations.
/// Handles directory scanning and manifest updates.
class FileSystemDataSource {
  final _uuid = const Uuid();

  /// Scans a directory for supported media files (videos and images).
  ///
  /// [directoryPath] - The directory path to scan.
  ///
  /// Returns a list of [MediaFile] entities with status 'pending'.
  ///
  /// Throws [FileSystemException] if directory doesn't exist or is inaccessible.
  Future<List<MediaFile>> scanDirectory(String directoryPath) async {
    try {
      final directory = Directory(directoryPath);

      if (!await directory.exists()) {
        throw FileSystemException(
          message: 'Directory does not exist',
          path: directoryPath,
        );
      }

      final allExtensions = [
        ...supportedVideoExtensions,
        ...supportedImageExtensions,
      ];

      final files = <MediaFile>[];
      await for (final entity in directory.list(recursive: false)) {
        if (entity is File) {
          final extension = path.extension(entity.path).toLowerCase();
          if (allExtensions.contains(extension)) {
            files.add(
              MediaFile(
                id: _uuid.v4(),
                path: path.absolute(entity.path),
                status: MediaFileStatus.pending,
              ),
            );
          }
        }
      }

      return files;
    } on FileSystemException {
      rethrow;
    } catch (e) {
      throw FileSystemException(
        message: 'Failed to scan directory: ${e.toString()}',
        path: directoryPath,
      );
    }
  }

  /// Updates the exercises manifest JSON file with new file paths.
  ///
  /// Reads the manifest, matches files by filename stem to exercise ID,
  /// and updates video/image paths with relative paths.
  ///
  /// [manifestPath] - Path to the exercises_manifest.json file.
  /// [files] - List of processed media files with output paths.
  ///
  /// Throws [ManifestException] on JSON parse errors or file write failures.
  Future<void> updateManifest(
    String manifestPath,
    List<MediaFile> files,
  ) async {
    try {
      final manifestFile = File(manifestPath);

      if (!await manifestFile.exists()) {
        throw ManifestException(
          message: 'Manifest file does not exist',
          manifestPath: manifestPath,
        );
      }

      // Read and parse JSON
      final content = await manifestFile.readAsString();
      final jsonData = jsonDecode(content) as Map<String, dynamic>;

      // Expect manifest to have an 'exercises' array
      if (!jsonData.containsKey('exercises')) {
        throw ManifestException(
          message: 'Manifest missing "exercises" key',
          manifestPath: manifestPath,
        );
      }

      final exercises = jsonData['exercises'] as List<dynamic>;

      // Process each file and update manifest
      for (final file in files) {
        if (file.status != MediaFileStatus.completed) {
          continue; // Skip files that weren't successfully processed
        }

        // Extract filename stem (without extension)
        final inputStem = path.basenameWithoutExtension(file.path);

        // Find matching exercise by ID (assuming ID matches filename stem)
        final exerciseIndex = exercises.indexWhere(
          (ex) => ex is Map<String, dynamic> && ex['id'] == inputStem,
        );

        if (exerciseIndex == -1) {
          continue; // No matching exercise found, skip
        }

        final exercise = exercises[exerciseIndex] as Map<String, dynamic>;

        // Update video path if outputVideoPath exists
        if (file.outputVideoPath != null) {
          final videoFilename = path.basename(file.outputVideoPath!);
          exercise['video'] = 'assets/media/$videoFilename';
        }

        // Update image path if outputImagePath exists
        if (file.outputImagePath != null) {
          final imageFilename = path.basename(file.outputImagePath!);
          exercise['image'] = 'assets/media/$imageFilename';
        }
      }

      // Atomic write: write to temp file first
      final tempPath = '$manifestPath.tmp';
      final tempFile = File(tempPath);

      // Encode JSON with pretty printing for readability
      const encoder = JsonEncoder.withIndent('  ');
      final updatedContent = encoder.convert(jsonData);

      await tempFile.writeAsString(updatedContent);

      // Rename temp file to final path (atomic operation)
      await tempFile.rename(manifestPath);
    } on ManifestException {
      rethrow;
    } on FormatException catch (e) {
      throw ManifestException(
        message: 'Failed to parse JSON: ${e.message}',
        manifestPath: manifestPath,
      );
    } catch (e) {
      throw ManifestException(
        message: 'Failed to update manifest: ${e.toString()}',
        manifestPath: manifestPath,
      );
    }
  }
}
