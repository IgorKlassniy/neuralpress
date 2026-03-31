import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/media_file.dart';
import '../entities/processing_config.dart';

/// Abstract repository interface for media processing operations.
/// This interface is defined in the Domain layer and will be implemented
/// in the Data layer. All methods return Either<Failure, Success> for
/// functional error handling.
abstract class IMediaRepository {
  /// Scans a directory for supported media files (videos and images).
  ///
  /// Returns a list of [MediaFile] entities with status 'pending'.
  ///
  /// [path] - The directory path to scan.
  ///
  /// Returns [Either] containing:
  /// - [Right] with [List<MediaFile>] on success
  /// - [Left] with [Failure] on error
  Future<Either<Failure, List<MediaFile>>> scanDirectory(String path);

  /// Compresses a video file using FFmpeg with the specified configuration.
  ///
  /// [file] - The media file to compress.
  /// [config] - Processing configuration (CRF, height, FPS, etc.).
  ///
  /// Returns [Either] containing:
  /// - [Right] with updated [MediaFile] (outputVideoPath set) on success
  /// - [Left] with [Failure] on error
  Future<Either<Failure, MediaFile>> compressVideo(
    MediaFile file,
    ProcessingConfig config,
  );

  /// Compresses/converts an image file to WebP format.
  ///
  /// [file] - The media file to compress.
  /// [config] - Processing configuration (maxImageWidth, outputDir).
  ///
  /// Returns [Either] containing:
  /// - [Right] with updated [MediaFile] (outputImagePath set) on success
  /// - [Left] with [Failure] on error
  Future<Either<Failure, MediaFile>> compressImage(
    MediaFile file,
    ProcessingConfig config,
  );

  /// Updates the exercises manifest JSON file with new file paths.
  ///
  /// Matches files by filename stem to exercise ID and updates paths.
  ///
  /// [files] - List of processed media files with output paths.
  /// [manifestPath] - Path to the exercises_manifest.json file.
  ///
  /// Returns [Either] containing:
  /// - [Right] with [Unit] on success
  /// - [Left] with [Failure] on error
  Future<Either<Failure, Unit>> updateManifest(
    List<MediaFile> files,
    String manifestPath,
  );
}
