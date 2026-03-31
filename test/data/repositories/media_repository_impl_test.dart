import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:neuralpress/src/core/errors/exceptions.dart';
import 'package:neuralpress/src/core/errors/failures.dart';
import 'package:neuralpress/src/features/media_optimizer/data/datasources/ffmpeg_local_data_source.dart';
import 'package:neuralpress/src/features/media_optimizer/data/datasources/file_system_data_source.dart';
import 'package:neuralpress/src/features/media_optimizer/data/repositories/media_repository_impl.dart';
import 'package:neuralpress/src/features/media_optimizer/domain/entities/media_file.dart';
import 'package:neuralpress/src/features/media_optimizer/domain/entities/processing_config.dart';

// Mock classes
class MockFFmpegLocalDataSource extends Mock implements FFmpegLocalDataSource {}

class MockFileSystemDataSource extends Mock implements FileSystemDataSource {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ProcessingConfig());
  });

  group('MediaRepositoryImpl', () {
    late MediaRepositoryImpl repository;
    late MockFFmpegLocalDataSource mockFFmpegDataSource;
    late MockFileSystemDataSource mockFileSystemDataSource;
    late Directory tempDir;

    setUp(() {
      mockFFmpegDataSource = MockFFmpegLocalDataSource();
      mockFileSystemDataSource = MockFileSystemDataSource();
      repository = MediaRepositoryImpl(
        ffmpegDataSource: mockFFmpegDataSource,
        fileSystemDataSource: mockFileSystemDataSource,
      );
      tempDir = Directory.systemTemp.createTempSync('neuralpress_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    group('scanDirectory', () {
      test(
        'Given valid directory path, When scanDirectory called, Then returns Right with list of MediaFiles',
        () async {
          final files = [
            MediaFile(id: 'id1', path: '/path/to/file1.mp4'),
            MediaFile(id: 'id2', path: '/path/to/file2.mp4'),
          ];

          when(() => mockFileSystemDataSource.scanDirectory(any()))
              .thenAnswer((_) async => files);

          final result = await repository.scanDirectory('/path/to/dir');

          expect(result, isA<Right<Failure, List<MediaFile>>>());
          result.fold(
            (failure) => fail('Expected Right, got Left: $failure'),
            (success) => expect(success, files),
          );
        },
      );

      test(
        'Given FileSystemException, When scanDirectory called, Then returns Left with FileSystemFailure',
        () async {
          when(() => mockFileSystemDataSource.scanDirectory(any()))
              .thenThrow(const FileSystemException(
            message: 'Directory does not exist',
            path: '/path/to/dir',
          ));

          final result = await repository.scanDirectory('/path/to/dir');

          expect(result, isA<Left<Failure, List<MediaFile>>>());
          result.fold(
            (failure) {
              expect(failure, isA<FileSystemFailure>());
              failure.when(
                ffmpeg: (message, stderr) => fail('Expected FileSystemFailure'),
                fileSystem: (message, path) {
                  expect(message, 'Directory does not exist');
                  expect(path, '/path/to/dir');
                },
                manifest: (message, manifestPath) => fail('Expected FileSystemFailure'),
              );
            },
            (success) => fail('Expected Left, got Right'),
          );
        },
      );

      test(
        'Given unexpected error, When scanDirectory called, Then returns Left with FileSystemFailure',
        () async {
          when(() => mockFileSystemDataSource.scanDirectory(any()))
              .thenThrow(Exception('Unexpected error'));

          final result = await repository.scanDirectory('/path/to/dir');

          expect(result, isA<Left<Failure, List<MediaFile>>>());
          result.fold(
            (failure) {
              expect(failure, isA<FileSystemFailure>());
              expect(failure.message, contains('Unexpected error'));
            },
            (success) => fail('Expected Left, got Right'),
          );
        },
      );
    });

    group('compressVideo', () {
      late MediaFile testFile;
      late ProcessingConfig testConfig;
      late File inputFile;
      late File outputFile;

      setUp(() {
        testFile = MediaFile(
          id: 'test-id',
          path: '${tempDir.path}/input.mp4',
        );
        testConfig = ProcessingConfig(
          outputDir: tempDir.path,
          videoFormat: VideoFormat.mp4,
        );
        inputFile = File(testFile.path);
        outputFile = File('${tempDir.path}/input.mp4');
      });

      test(
        'Given null outputDir, When compressVideo called, Then returns Left with FileSystemFailure',
        () async {
          final configWithoutDir = ProcessingConfig(outputDir: null);

          final result = await repository.compressVideo(testFile, configWithoutDir);

          expect(result, isA<Left<Failure, MediaFile>>());
          result.fold(
            (failure) {
              expect(failure, isA<FileSystemFailure>());
              expect(failure.message, 'Output directory not set');
            },
            (success) => fail('Expected Left, got Right'),
          );
        },
      );

      test(
        'Given output path same as input path, When compressVideo called, Then adds _optimized suffix',
        () async {
          // Create input file
          await inputFile.writeAsBytes(List.filled(1000, 0));
          final configSameDir = ProcessingConfig(
            outputDir: tempDir.path,
            videoFormat: VideoFormat.mp4,
          );

          when(() => mockFFmpegDataSource.compressVideo(any(), any(), any()))
              .thenAnswer((_) async {});

          // Create output file (smaller)
          final optimizedFile = File('${tempDir.path}/input_optimized.mp4');
          await optimizedFile.writeAsBytes(List.filled(500, 0));

          final result = await repository.compressVideo(testFile, configSameDir);

          result.fold(
            (failure) => fail('Expected Right, got Left: $failure'),
            (success) {
              expect(success.outputVideoPath, contains('_optimized'));
            },
          );
        },
      );

      test(
        'Given MP3 format, When compressVideo called, Then routes to extractAudio',
        () async {
          await inputFile.writeAsBytes(List.filled(1000, 0));
          final config = ProcessingConfig(
            outputDir: '${tempDir.path}/output',
            videoFormat: VideoFormat.mp3,
          );

          when(() => mockFFmpegDataSource.extractAudio(any(), any(), any()))
              .thenAnswer((_) async {});

          // Create output directory
          Directory('${tempDir.path}/output').createSync(recursive: true);
          final outputFile = File('${tempDir.path}/output/input.mp3');
          await outputFile.writeAsBytes(List.filled(500, 0));

          final result = await repository.compressVideo(testFile, config);

          verify(() => mockFFmpegDataSource.extractAudio(any(), any(), any()))
              .called(1);
          expect(result.isRight(), isTrue);
        },
      );

      test(
        'Given GIF format, When compressVideo called, Then routes to convertToGif',
        () async {
          await inputFile.writeAsBytes(List.filled(1000, 0));
          final config = ProcessingConfig(
            outputDir: '${tempDir.path}/output',
            videoFormat: VideoFormat.gif,
          );

          when(() => mockFFmpegDataSource.convertToGif(any(), any(), any()))
              .thenAnswer((_) async {});

          // Create output directory
          Directory('${tempDir.path}/output').createSync(recursive: true);
          final outputFile = File('${tempDir.path}/output/input.gif');
          await outputFile.writeAsBytes(List.filled(500, 0));

          final result = await repository.compressVideo(testFile, config);

          verify(() => mockFFmpegDataSource.convertToGif(any(), any(), any()))
              .called(1);
          expect(result.isRight(), isTrue);
        },
      );

      test(
        'Given maxFileSizeMB set, When compressVideo called, Then routes to compressVideoWithSizeLimit',
        () async {
          await inputFile.writeAsBytes(List.filled(1000, 0));
          final config = ProcessingConfig(
            outputDir: '${tempDir.path}/output',
            videoFormat: VideoFormat.mp4,
            maxFileSizeMB: 10,
          );

          when(() => mockFFmpegDataSource.compressVideoWithSizeLimit(any(), any(), any()))
              .thenAnswer((_) async {});

          // Create output directory
          Directory('${tempDir.path}/output').createSync(recursive: true);
          final outputFile = File('${tempDir.path}/output/input.mp4');
          await outputFile.writeAsBytes(List.filled(500, 0));

          final result = await repository.compressVideo(testFile, config);

          verify(() => mockFFmpegDataSource.compressVideoWithSizeLimit(
                  any(), any(), any()))
              .called(1);
          expect(result.isRight(), isTrue);
        },
      );

      test(
        'Given compressed file larger than original, When compressVideo called, Then deletes output and returns original file',
        () async {
          await inputFile.writeAsBytes(List.filled(1000, 0));
          // Note: Since outputDir is same as input dir, output will be input_optimized.mp4
          final largerFile = File('${tempDir.path}/input_optimized.mp4');
          
          when(() => mockFFmpegDataSource.compressVideo(any(), any(), any()))
              .thenAnswer((_) async {
            // Create the output file after FFmpeg "completes"
            await largerFile.writeAsBytes(List.filled(2000, 0));
          });

          final result = await repository.compressVideo(testFile, testConfig);

          result.fold(
            (failure) => fail('Expected Right, got Left: $failure'),
            (success) {
              expect(success.outputVideoPath, testFile.path);
              expect(success.errorMessage, 'Already optimized (skipped)');
              expect(largerFile.existsSync(), isFalse); // File deleted
            },
          );
        },
      );

      test(
        'Given MP3 format, When compressVideo called, Then skips size check',
        () async {
          await inputFile.writeAsBytes(List.filled(1000, 0));
          final config = ProcessingConfig(
            outputDir: '${tempDir.path}/output',
            videoFormat: VideoFormat.mp3,
          );

          when(() => mockFFmpegDataSource.extractAudio(any(), any(), any()))
              .thenAnswer((_) async {});

          // Create output directory
          Directory('${tempDir.path}/output').createSync(recursive: true);
          final outputFile = File('${tempDir.path}/output/input.mp3');
          await outputFile.writeAsBytes(List.filled(2000, 0)); // Larger, but MP3 skips check

          final result = await repository.compressVideo(testFile, config);

          expect(result.isRight(), isTrue);
          expect(outputFile.existsSync(), isTrue); // File not deleted
        },
      );

      test(
        'Given FFmpegException, When compressVideo called, Then returns Left with FFmpegFailure',
        () async {
          when(() => mockFFmpegDataSource.compressVideo(any(), any(), any()))
              .thenThrow(const FFmpegException(
            message: 'FFmpeg failed',
            stderr: 'Error details',
          ));

          final result = await repository.compressVideo(testFile, testConfig);

          expect(result, isA<Left<Failure, MediaFile>>());
          result.fold(
            (failure) {
              expect(failure, isA<FFmpegFailure>());
              failure.when(
                ffmpeg: (message, stderr) {
                  expect(message, 'FFmpeg failed');
                  expect(stderr, 'Error details');
                },
                fileSystem: (message, path) => fail('Expected FFmpegFailure'),
                manifest: (message, manifestPath) => fail('Expected FFmpegFailure'),
              );
            },
            (success) => fail('Expected Left, got Right'),
          );
        },
      );
    });

    group('compressImage', () {
      late MediaFile testFile;
      late ProcessingConfig testConfig;
      late File inputFile;

      setUp(() {
        testFile = MediaFile(
          id: 'test-id',
          path: '${tempDir.path}/input.jpg',
        );
        testConfig = ProcessingConfig(
          outputDir: '${tempDir.path}/output',
          imageFormat: ImageFormat.webp,
        );
        inputFile = File(testFile.path);
      });

      test(
        'Given null outputDir, When compressImage called, Then returns Left with FileSystemFailure',
        () async {
          final configWithoutDir = ProcessingConfig(outputDir: null);

          final result = await repository.compressImage(testFile, configWithoutDir);

          expect(result, isA<Left<Failure, MediaFile>>());
          result.fold(
            (failure) {
              expect(failure, isA<FileSystemFailure>());
              expect(failure.message, 'Output directory not set');
            },
            (success) => fail('Expected Left, got Right'),
          );
        },
      );

      test(
        'Given successful compression, When compressImage called, Then returns Right with updated file',
        () async {
          await inputFile.writeAsBytes(List.filled(1000, 0));

          when(() => mockFFmpegDataSource.compressImage(any(), any(), any()))
              .thenAnswer((_) async {});

          // Create output directory
          Directory('${tempDir.path}/output').createSync(recursive: true);
          final outputFile = File('${tempDir.path}/output/input.webp');
          await outputFile.writeAsBytes(List.filled(500, 0));

          final result = await repository.compressImage(testFile, testConfig);

          result.fold(
            (failure) => fail('Expected Right, got Left: $failure'),
            (success) {
              expect(success.outputImagePath, contains('input.webp'));
              expect(success.status, MediaFileStatus.completed);
            },
          );
        },
      );

      test(
        'Given compressed file larger than original, When compressImage called, Then deletes output and returns original',
        () async {
          await inputFile.writeAsBytes(List.filled(1000, 0));
          // Create output directory
          Directory('${tempDir.path}/output').createSync(recursive: true);
          final largerFile = File('${tempDir.path}/output/input.webp');

          when(() => mockFFmpegDataSource.compressImage(any(), any(), any()))
              .thenAnswer((_) async {
            // Create the output file after FFmpeg "completes"
            await largerFile.writeAsBytes(List.filled(2000, 0));
          });

          final result = await repository.compressImage(testFile, testConfig);

          result.fold(
            (failure) => fail('Expected Right, got Left: $failure'),
            (success) {
              expect(success.outputImagePath, testFile.path);
              expect(success.errorMessage, 'Already optimized (skipped)');
              expect(largerFile.existsSync(), isFalse);
            },
          );
        },
      );
    });

    group('updateManifest', () {
      test(
        'Given valid manifest and files, When updateManifest called, Then returns Right with unit',
        () async {
          when(() => mockFileSystemDataSource.updateManifest(any(), any()))
              .thenAnswer((_) async {});

          final result = await repository.updateManifest([], '/path/to/manifest.json');

          expect(result, isA<Right<Failure, Unit>>());
        },
      );

      test(
        'Given ManifestException, When updateManifest called, Then returns Left with ManifestFailure',
        () async {
          when(() => mockFileSystemDataSource.updateManifest(any(), any()))
              .thenThrow(const ManifestException(
            message: 'Failed to parse JSON',
            manifestPath: '/path/to/manifest.json',
          ));

          final result = await repository.updateManifest([], '/path/to/manifest.json');

          expect(result, isA<Left<Failure, Unit>>());
          result.fold(
            (failure) {
              expect(failure, isA<ManifestFailure>());
              expect(failure.message, 'Failed to parse JSON');
            },
            (success) => fail('Expected Left, got Right'),
          );
        },
      );
    });
  });
}
