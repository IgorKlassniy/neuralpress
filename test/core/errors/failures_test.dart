import 'package:flutter_test/flutter_test.dart';
import 'package:neuralpress/src/core/errors/failures.dart';

void main() {
  group('Failure', () {
    group('FFmpegFailure', () {
      test(
        'Given FFmpegFailure factory, When created with message, Then returns Failure with correct type and message',
        () {
          const failure = Failure.ffmpeg(
            message: 'FFmpeg processing failed',
          );

          expect(failure, isA<FFmpegFailure>());
          failure.when(
            ffmpeg: (message, stderr) {
              expect(message, 'FFmpeg processing failed');
              expect(stderr, isNull);
            },
            fileSystem: (message, path) => fail('Expected FFmpegFailure'),
            manifest: (message, manifestPath) => fail('Expected FFmpegFailure'),
          );
        },
      );

      test(
        'Given FFmpegFailure factory, When created with message and stderr, Then returns Failure with both values',
        () {
          const failure = Failure.ffmpeg(
            message: 'FFmpeg processing failed',
            stderr: 'Error: Invalid codec',
          );

          expect(failure, isA<FFmpegFailure>());
          failure.when(
            ffmpeg: (message, stderr) {
              expect(message, 'FFmpeg processing failed');
              expect(stderr, 'Error: Invalid codec');
            },
            fileSystem: (message, path) => fail('Expected FFmpegFailure'),
            manifest: (message, manifestPath) => fail('Expected FFmpegFailure'),
          );
        },
      );

      test(
        'Given FFmpegFailure, When pattern matched, Then matches correctly',
        () {
          const failure = Failure.ffmpeg(
            message: 'FFmpeg error',
            stderr: 'stderr output',
          );

          final result = failure.when(
            ffmpeg: (message, stderr) => 'FFmpeg: $message',
            fileSystem: (message, path) => 'FileSystem: $message',
            manifest: (message, manifestPath) => 'Manifest: $message',
          );

          expect(result, 'FFmpeg: FFmpeg error');
        },
      );
    });

    group('FileSystemFailure', () {
      test(
        'Given FileSystemFailure factory, When created with message, Then returns Failure with correct type and message',
        () {
          const failure = Failure.fileSystem(
            message: 'Directory does not exist',
          );

          expect(failure, isA<FileSystemFailure>());
          failure.when(
            ffmpeg: (message, stderr) => fail('Expected FileSystemFailure'),
            fileSystem: (message, path) {
              expect(message, 'Directory does not exist');
              expect(path, isNull);
            },
            manifest: (message, manifestPath) => fail('Expected FileSystemFailure'),
          );
        },
      );

      test(
        'Given FileSystemFailure factory, When created with message and path, Then returns Failure with both values',
        () {
          const failure = Failure.fileSystem(
            message: 'Directory does not exist',
            path: '/path/to/directory',
          );

          expect(failure, isA<FileSystemFailure>());
          failure.when(
            ffmpeg: (message, stderr) => fail('Expected FileSystemFailure'),
            fileSystem: (message, path) {
              expect(message, 'Directory does not exist');
              expect(path, '/path/to/directory');
            },
            manifest: (message, manifestPath) => fail('Expected FileSystemFailure'),
          );
        },
      );

      test(
        'Given FileSystemFailure, When pattern matched, Then matches correctly',
        () {
          const failure = Failure.fileSystem(
            message: 'File system error',
            path: '/some/path',
          );

          final result = failure.when(
            ffmpeg: (message, stderr) => 'FFmpeg: $message',
            fileSystem: (message, path) => 'FileSystem: $message at $path',
            manifest: (message, manifestPath) => 'Manifest: $message',
          );

          expect(result, 'FileSystem: File system error at /some/path');
        },
      );
    });

    group('ManifestFailure', () {
      test(
        'Given ManifestFailure factory, When created with message, Then returns Failure with correct type and message',
        () {
          const failure = Failure.manifest(
            message: 'Failed to parse JSON',
          );

          expect(failure, isA<ManifestFailure>());
          failure.when(
            ffmpeg: (message, stderr) => fail('Expected ManifestFailure'),
            fileSystem: (message, path) => fail('Expected ManifestFailure'),
            manifest: (message, manifestPath) {
              expect(message, 'Failed to parse JSON');
              expect(manifestPath, isNull);
            },
          );
        },
      );

      test(
        'Given ManifestFailure factory, When created with message and manifestPath, Then returns Failure with both values',
        () {
          const failure = Failure.manifest(
            message: 'Failed to parse JSON',
            manifestPath: '/path/to/manifest.json',
          );

          expect(failure, isA<ManifestFailure>());
          failure.when(
            ffmpeg: (message, stderr) => fail('Expected ManifestFailure'),
            fileSystem: (message, path) => fail('Expected ManifestFailure'),
            manifest: (message, manifestPath) {
              expect(message, 'Failed to parse JSON');
              expect(manifestPath, '/path/to/manifest.json');
            },
          );
        },
      );

      test(
        'Given ManifestFailure, When pattern matched, Then matches correctly',
        () {
          const failure = Failure.manifest(
            message: 'Manifest error',
            manifestPath: '/path/to/manifest.json',
          );

          final result = failure.when(
            ffmpeg: (message, stderr) => 'FFmpeg: $message',
            fileSystem: (message, path) => 'FileSystem: $message',
            manifest: (message, manifestPath) => 'Manifest: $message at $manifestPath',
          );

          expect(result, 'Manifest: Manifest error at /path/to/manifest.json');
        },
      );
    });

    group('Pattern Matching', () {
      test(
        'Given different Failure types, When pattern matched with when, Then returns correct branch',
        () {
          const failures = [
            Failure.ffmpeg(message: 'FFmpeg error'),
            Failure.fileSystem(message: 'FileSystem error'),
            Failure.manifest(message: 'Manifest error'),
          ];

          final results = failures.map((failure) => failure.when(
                ffmpeg: (message, stderr) => 'FFmpeg',
                fileSystem: (message, path) => 'FileSystem',
                manifest: (message, manifestPath) => 'Manifest',
              ));

          expect(results, ['FFmpeg', 'FileSystem', 'Manifest']);
        },
      );

      test(
        'Given Failure, When using maybeWhen, Then handles null case correctly',
        () {
          const failure = Failure.ffmpeg(message: 'Error');

          final result = failure.maybeWhen(
            ffmpeg: (message, stderr) => 'FFmpeg',
            orElse: () => 'Other',
          );

          expect(result, 'FFmpeg');
        },
      );
    });
  });
}
