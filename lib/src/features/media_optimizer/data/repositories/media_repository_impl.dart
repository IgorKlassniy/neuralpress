import 'dart:io';
import 'package:fpdart/fpdart.dart';
import 'package:path/path.dart' as path;
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/media_file.dart';
import '../../domain/entities/processing_config.dart';
import '../../domain/repositories/i_media_repository.dart';
import '../datasources/ffmpeg_local_data_source.dart';
import '../datasources/file_system_data_source.dart';

/// Implementation of [IMediaRepository] that bridges Domain and Data layers.
/// Converts exceptions to [Either<Failure, Success>] for functional error handling.
class MediaRepositoryImpl implements IMediaRepository {
  final FFmpegLocalDataSource _ffmpegDataSource;
  final FileSystemDataSource _fileSystemDataSource;

  MediaRepositoryImpl({
    required FFmpegLocalDataSource ffmpegDataSource,
    required FileSystemDataSource fileSystemDataSource,
  })  : _ffmpegDataSource = ffmpegDataSource,
        _fileSystemDataSource = fileSystemDataSource;

  @override
  Future<Either<Failure, List<MediaFile>>> scanDirectory(String path) async {
    try {
      final files = await _fileSystemDataSource.scanDirectory(path);
      return Right(files);
    } on FileSystemException catch (e) {
      return Left(
        Failure.fileSystem(
          message: e.message,
          path: e.path,
        ),
      );
    } catch (e) {
      return Left(
        Failure.fileSystem(
          message: 'Unexpected error scanning directory: ${e.toString()}',
          path: path,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, MediaFile>> compressVideo(
    MediaFile file,
    ProcessingConfig config,
  ) async {
    try {
      // Validate output directory
      if (config.outputDir == null) {
        return Left(
          Failure.fileSystem(
            message: 'Output directory not set',
            path: '',
          ),
        );
      }

      // Determine output extension based on format
      final inputStem = path.basenameWithoutExtension(file.path);
      final videoFormat = config.videoFormat ?? VideoFormat.mp4;
      final extension = _getVideoFormatExtension(videoFormat);
      var outputFilename = '$inputStem$extension';
      var outputPath = path.join(config.outputDir!, outputFilename);

      // CRITICAL: Prevent overwriting the original file
      // If output path would be the same as input path, add a suffix to output filename
      final normalizedInputPath = path.normalize(path.absolute(file.path));
      final normalizedOutputPath = path.normalize(path.absolute(outputPath));
      if (normalizedInputPath == normalizedOutputPath) {
        // Add suffix to avoid overwriting original
        final nameWithoutExt = path.basenameWithoutExtension(outputFilename);
        outputFilename = '${nameWithoutExt}_optimized$extension';
        outputPath = path.join(config.outputDir!, outputFilename);
      }

      // Ensure output directory exists
      final outputDir = Directory(config.outputDir!);
      if (!await outputDir.exists()) {
        await outputDir.create(recursive: true);
      }

      // Route to appropriate FFmpeg method based on config
      if (videoFormat == VideoFormat.mp3) {
        await _ffmpegDataSource.extractAudio(file.path, outputPath, config);
      } else if (videoFormat == VideoFormat.gif) {
        await _ffmpegDataSource.convertToGif(file.path, outputPath, config);
      } else if (config.maxFileSizeMB != null) {
        await _ffmpegDataSource.compressVideoWithSizeLimit(
        file.path,
        outputPath,
        config,
      );
      } else {
        await _ffmpegDataSource.compressVideo(file.path, outputPath, config);
      }

      // ЛОГИКА "НЕ НАВРЕДИ" - проверка размера файла
      // Skip size check for audio extraction (MP3) - it's always smaller
      if (videoFormat != VideoFormat.mp3) {
        final originalFile = File(file.path);
        final compressedFile = File(outputPath);

        final originalSize = await originalFile.length();
        final compressedSize = await compressedFile.length();

        // Если сжатый файл больше или равен исходному
        if (compressedSize >= originalSize) {
          // Удаляем неудачную попытку сжатия
          await compressedFile.delete();
          
          // Возвращаем исходный файл, помечаем как completed
          // Выходной путь = входной путь (файл остался нетронутым)
          return Right(file.copyWith(
            status: MediaFileStatus.completed,
            outputVideoPath: file.path, // Выходной путь = входной путь
            errorMessage: 'Already optimized (skipped)',
          ));
        }
      }

      // Если сжатие удалось (новый файл меньше) или это аудио извлечение
      final updatedFile = file.copyWith(
        outputVideoPath: outputPath,
        status: MediaFileStatus.completed,
      );

      return Right(updatedFile);
    } on FFmpegException catch (e) {
      return Left(
        Failure.ffmpeg(
          message: e.message,
          stderr: e.stderr,
        ),
      );
    } on FileSystemException catch (e) {
      return Left(
        Failure.fileSystem(
          message: e.message,
          path: e.path,
        ),
      );
    } catch (e) {
      return Left(
        Failure.ffmpeg(
          message: 'Unexpected error compressing video: ${e.toString()}',
          stderr: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, MediaFile>> compressImage(
    MediaFile file,
    ProcessingConfig config,
  ) async {
    try {
      // Validate output directory
      if (config.outputDir == null) {
        return Left(
          Failure.fileSystem(
            message: 'Output directory not set',
            path: '',
          ),
        );
      }

      // Generate output filename based on imageFormat
      final inputStem = path.basenameWithoutExtension(file.path);
      final imageFormat = config.imageFormat ?? ImageFormat.webp;
      final extension = _getImageFormatExtension(imageFormat);
      var outputFilename = '$inputStem$extension';
      var outputPath = path.join(config.outputDir!, outputFilename);

      // CRITICAL: Prevent overwriting the original file
      // If output path would be the same as input path, add a suffix to output filename
      final normalizedInputPath = path.normalize(path.absolute(file.path));
      final normalizedOutputPath = path.normalize(path.absolute(outputPath));
      if (normalizedInputPath == normalizedOutputPath) {
        // Add suffix to avoid overwriting original
        final nameWithoutExt = path.basenameWithoutExtension(outputFilename);
        outputFilename = '${nameWithoutExt}_optimized$extension';
        outputPath = path.join(config.outputDir!, outputFilename);
      }

      // Ensure output directory exists
      final outputDir = Directory(config.outputDir!);
      if (!await outputDir.exists()) {
        await outputDir.create(recursive: true);
      }

      // Compress image
      await _ffmpegDataSource.compressImage(
        file.path,
        outputPath,
        config,
      );

      // ЛОГИКА "НЕ НАВРЕДИ" - проверка размера файла
      final originalFile = File(file.path);
      final compressedFile = File(outputPath);

      final originalSize = await originalFile.length();
      final compressedSize = await compressedFile.length();

      // Если сжатый файл больше или равен исходному
      if (compressedSize >= originalSize) {
        // Удаляем неудачную попытку сжатия
        await compressedFile.delete();
        
        // Возвращаем исходный файл, помечаем как completed
        // Выходной путь = входной путь (файл остался нетронутым)
        return Right(file.copyWith(
          status: MediaFileStatus.completed,
          outputImagePath: file.path, // Выходной путь = входной путь
          errorMessage: 'Already optimized (skipped)',
        ));
      }

      // Если сжатие удалось (новый файл меньше)
      final updatedFile = file.copyWith(
        outputImagePath: outputPath,
        status: MediaFileStatus.completed,
      );

      return Right(updatedFile);
    } on FFmpegException catch (e) {
      return Left(
        Failure.ffmpeg(
          message: e.message,
          stderr: e.stderr,
        ),
      );
    } on FileSystemException catch (e) {
      return Left(
        Failure.fileSystem(
          message: e.message,
          path: e.path,
        ),
      );
    } catch (e) {
      return Left(
        Failure.ffmpeg(
          message: 'Unexpected error compressing image: ${e.toString()}',
          stderr: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> updateManifest(
    List<MediaFile> files,
    String manifestPath,
  ) async {
    try {
      await _fileSystemDataSource.updateManifest(manifestPath, files);
      return const Right(unit);
    } on ManifestException catch (e) {
      return Left(
        Failure.manifest(
          message: e.message,
          manifestPath: e.manifestPath,
        ),
      );
    } on FileSystemException catch (e) {
      return Left(
        Failure.fileSystem(
          message: e.message,
          path: e.path,
        ),
      );
    } catch (e) {
      return Left(
        Failure.manifest(
          message: 'Unexpected error updating manifest: ${e.toString()}',
          manifestPath: manifestPath,
        ),
      );
    }
  }

  /// Gets the file extension for a video format.
  String _getVideoFormatExtension(VideoFormat format) {
    switch (format) {
      case VideoFormat.mp4:
        return '.mp4';
      case VideoFormat.mov:
        return '.mov';
      case VideoFormat.avi:
        return '.avi';
      case VideoFormat.mkv:
        return '.mkv';
      case VideoFormat.gif:
        return '.gif';
      case VideoFormat.mp3:
        return '.mp3';
    }
  }

  /// Gets the file extension for an image format.
  String _getImageFormatExtension(ImageFormat format) {
    switch (format) {
      case ImageFormat.jpg:
        return '.jpg';
      case ImageFormat.png:
        return '.png';
      case ImageFormat.webp:
        return '.webp';
    }
  }
}
