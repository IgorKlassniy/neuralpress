import 'package:flutter_test/flutter_test.dart';
import 'package:neuralpress/src/core/errors/exceptions.dart';

void main() {
  group('FFmpegException', () {
    test(
      'Given FFmpegException with message and stderr, When toString called, Then returns formatted string with both',
      () {
        const exception = FFmpegException(
          message: 'FFmpeg processing failed',
          stderr: 'Error: Invalid codec',
        );

        final result = exception.toString();

        expect(result, contains('FFmpegException'));
        expect(result, contains('FFmpeg processing failed'));
        expect(result, contains('Stderr:'));
        expect(result, contains('Error: Invalid codec'));
      },
    );

    test(
      'Given FFmpegException with message only, When toString called, Then returns formatted string without stderr',
      () {
        const exception = FFmpegException(
          message: 'FFmpeg processing failed',
        );

        final result = exception.toString();

        expect(result, contains('FFmpegException'));
        expect(result, contains('FFmpeg processing failed'));
        expect(result, isNot(contains('Stderr:')));
      },
    );

    test(
      'Given FFmpegException with empty stderr, When toString called, Then returns formatted string without stderr',
      () {
        const exception = FFmpegException(
          message: 'FFmpeg processing failed',
          stderr: '',
        );

        final result = exception.toString();

        expect(result, contains('FFmpegException'));
        expect(result, contains('FFmpeg processing failed'));
        expect(result, isNot(contains('Stderr:')));
      },
    );
  });

  group('FileSystemException', () {
    test(
      'Given FileSystemException with message and path, When toString called, Then returns formatted string with both',
      () {
        const exception = FileSystemException(
          message: 'Directory does not exist',
          path: '/path/to/directory',
        );

        final result = exception.toString();

        expect(result, contains('FileSystemException'));
        expect(result, contains('Directory does not exist'));
        expect(result, contains('Path:'));
        expect(result, contains('/path/to/directory'));
      },
    );

    test(
      'Given FileSystemException with message only, When toString called, Then returns formatted string without path',
      () {
        const exception = FileSystemException(
          message: 'Directory does not exist',
        );

        final result = exception.toString();

        expect(result, contains('FileSystemException'));
        expect(result, contains('Directory does not exist'));
        expect(result, isNot(contains('Path:')));
      },
    );

    test(
      'Given FileSystemException with null path, When toString called, Then returns formatted string without path',
      () {
        const exception = FileSystemException(
          message: 'Directory does not exist',
          path: null,
        );

        final result = exception.toString();

        expect(result, contains('FileSystemException'));
        expect(result, contains('Directory does not exist'));
        expect(result, isNot(contains('Path:')));
      },
    );
  });

  group('ManifestException', () {
    test(
      'Given ManifestException with message and manifestPath, When toString called, Then returns formatted string with both',
      () {
        const exception = ManifestException(
          message: 'Failed to parse JSON',
          manifestPath: '/path/to/manifest.json',
        );

        final result = exception.toString();

        expect(result, contains('ManifestException'));
        expect(result, contains('Failed to parse JSON'));
        expect(result, contains('Manifest Path:'));
        expect(result, contains('/path/to/manifest.json'));
      },
    );

    test(
      'Given ManifestException with message only, When toString called, Then returns formatted string without manifestPath',
      () {
        const exception = ManifestException(
          message: 'Failed to parse JSON',
        );

        final result = exception.toString();

        expect(result, contains('ManifestException'));
        expect(result, contains('Failed to parse JSON'));
        expect(result, isNot(contains('Manifest Path:')));
      },
    );

    test(
      'Given ManifestException with null manifestPath, When toString called, Then returns formatted string without manifestPath',
      () {
        const exception = ManifestException(
          message: 'Failed to parse JSON',
          manifestPath: null,
        );

        final result = exception.toString();

        expect(result, contains('ManifestException'));
        expect(result, contains('Failed to parse JSON'));
        expect(result, isNot(contains('Manifest Path:')));
      },
    );
  });
}
