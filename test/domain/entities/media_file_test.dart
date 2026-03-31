import 'package:flutter_test/flutter_test.dart';
import 'package:neuralpress/src/features/media_optimizer/domain/entities/media_file.dart';

void main() {
  group('MediaFile', () {
    test(
      'Given required fields only, When created, Then returns MediaFile with default status',
      () {
        const file = MediaFile(
          id: 'test-id',
          path: '/path/to/file.mp4',
        );

        expect(file.id, 'test-id');
        expect(file.path, '/path/to/file.mp4');
        expect(file.status, MediaFileStatus.pending);
        expect(file.outputVideoPath, isNull);
        expect(file.outputImagePath, isNull);
        expect(file.errorMessage, isNull);
      },
    );

    test(
      'Given all fields, When created, Then returns MediaFile with all specified values',
      () {
        const file = MediaFile(
          id: 'test-id',
          path: '/path/to/file.mp4',
          status: MediaFileStatus.completed,
          outputVideoPath: '/path/to/output.mp4',
          outputImagePath: '/path/to/output.jpg',
          errorMessage: null,
        );

        expect(file.id, 'test-id');
        expect(file.path, '/path/to/file.mp4');
        expect(file.status, MediaFileStatus.completed);
        expect(file.outputVideoPath, '/path/to/output.mp4');
        expect(file.outputImagePath, '/path/to/output.jpg');
        expect(file.errorMessage, isNull);
      },
    );

    group('copyWith', () {
      test(
        'Given MediaFile, When copyWith with all fields, Then returns new MediaFile with updated values',
        () {
          const baseFile = MediaFile(
            id: 'original-id',
            path: '/original/path.mp4',
            status: MediaFileStatus.pending,
          );

          final updatedFile = baseFile.copyWith(
            id: 'new-id',
            path: '/new/path.mp4',
            status: MediaFileStatus.completed,
            outputVideoPath: '/output/video.mp4',
            outputImagePath: '/output/image.jpg',
            errorMessage: 'Error message',
          );

          expect(updatedFile.id, 'new-id');
          expect(updatedFile.path, '/new/path.mp4');
          expect(updatedFile.status, MediaFileStatus.completed);
          expect(updatedFile.outputVideoPath, '/output/video.mp4');
          expect(updatedFile.outputImagePath, '/output/image.jpg');
          expect(updatedFile.errorMessage, 'Error message');
        },
      );

      test(
        'Given MediaFile, When copyWith with null values, Then preserves original values',
        () {
          const baseFile = MediaFile(
            id: 'original-id',
            path: '/original/path.mp4',
            status: MediaFileStatus.completed,
            outputVideoPath: '/output/video.mp4',
            errorMessage: 'Original error',
          );

          final updatedFile = baseFile.copyWith(
            id: null,
            path: null,
            status: null,
            outputVideoPath: null,
            errorMessage: null,
          );

          expect(updatedFile.id, 'original-id');
          expect(updatedFile.path, '/original/path.mp4');
          expect(updatedFile.status, MediaFileStatus.completed);
          expect(updatedFile.outputVideoPath, '/output/video.mp4');
          expect(updatedFile.errorMessage, 'Original error');
        },
      );

      test(
        'Given MediaFile, When copyWith with partial fields, Then updates only specified fields',
        () {
          const baseFile = MediaFile(
            id: 'original-id',
            path: '/original/path.mp4',
            status: MediaFileStatus.pending,
          );

          final updatedFile = baseFile.copyWith(
            status: MediaFileStatus.processing,
            outputVideoPath: '/output/video.mp4',
          );

          expect(updatedFile.id, 'original-id'); // Preserved
          expect(updatedFile.path, '/original/path.mp4'); // Preserved
          expect(updatedFile.status, MediaFileStatus.processing);
          expect(updatedFile.outputVideoPath, '/output/video.mp4');
        },
      );
    });

    group('Equatable', () {
      test(
        'Given two MediaFiles with same values, When compared, Then they are equal',
        () {
          const file1 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            status: MediaFileStatus.completed,
            outputVideoPath: '/output/video.mp4',
          );

          const file2 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            status: MediaFileStatus.completed,
            outputVideoPath: '/output/video.mp4',
          );

          expect(file1, equals(file2));
          expect(file1.hashCode, equals(file2.hashCode));
        },
      );

      test(
        'Given two MediaFiles with different id, When compared, Then they are not equal',
        () {
          const file1 = MediaFile(
            id: 'id-1',
            path: '/path/to/file.mp4',
          );

          const file2 = MediaFile(
            id: 'id-2',
            path: '/path/to/file.mp4',
          );

          expect(file1, isNot(equals(file2)));
        },
      );

      test(
        'Given two MediaFiles with different path, When compared, Then they are not equal',
        () {
          const file1 = MediaFile(
            id: 'test-id',
            path: '/path/to/file1.mp4',
          );

          const file2 = MediaFile(
            id: 'test-id',
            path: '/path/to/file2.mp4',
          );

          expect(file1, isNot(equals(file2)));
        },
      );

      test(
        'Given two MediaFiles with different status, When compared, Then they are not equal',
        () {
          const file1 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            status: MediaFileStatus.pending,
          );

          const file2 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            status: MediaFileStatus.completed,
          );

          expect(file1, isNot(equals(file2)));
        },
      );

      test(
        'Given two MediaFiles with different outputVideoPath, When compared, Then they are not equal',
        () {
          const file1 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            outputVideoPath: '/output/video1.mp4',
          );

          const file2 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            outputVideoPath: '/output/video2.mp4',
          );

          expect(file1, isNot(equals(file2)));
        },
      );

      test(
        'Given two MediaFiles where one has null outputVideoPath, When compared, Then they are not equal',
        () {
          const file1 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            outputVideoPath: null,
          );

          const file2 = MediaFile(
            id: 'test-id',
            path: '/path/to/file.mp4',
            outputVideoPath: '/output/video.mp4',
          );

          expect(file1, isNot(equals(file2)));
        },
      );
    });

    group('MediaFileStatus', () {
      test(
        'Given MediaFileStatus enum, When accessed, Then all expected values exist',
        () {
          expect(MediaFileStatus.pending, isNotNull);
          expect(MediaFileStatus.processing, isNotNull);
          expect(MediaFileStatus.completed, isNotNull);
          expect(MediaFileStatus.failed, isNotNull);
        },
      );

      test(
        'Given MediaFile with different statuses, When created, Then status is set correctly',
        () {
          const statuses = [
            MediaFileStatus.pending,
            MediaFileStatus.processing,
            MediaFileStatus.completed,
            MediaFileStatus.failed,
          ];

          for (final status in statuses) {
            final file = MediaFile(
              id: 'test-id',
              path: '/path/to/file.mp4',
              status: status,
            );
            expect(file.status, status);
          }
        },
      );
    });
  });
}
