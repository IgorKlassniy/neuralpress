import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:neuralpress/src/core/errors/exceptions.dart';
import 'package:neuralpress/src/core/utils/constants.dart';
import 'package:neuralpress/src/features/media_optimizer/data/datasources/file_system_data_source.dart';
import 'package:neuralpress/src/features/media_optimizer/domain/entities/media_file.dart';

void main() {
  group('FileSystemDataSource', () {
    late FileSystemDataSource dataSource;
    late Directory tempDir;

    setUp(() {
      dataSource = FileSystemDataSource();
      tempDir = Directory.systemTemp.createTempSync('neuralpress_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    group('scanDirectory', () {
      test(
        'Given directory with supported video files, When scanDirectory called, Then returns list of MediaFiles',
        () async {
          // Create test files
          File('${tempDir.path}/video1.mp4').createSync();
          File('${tempDir.path}/video2.mov').createSync();
          File('${tempDir.path}/video3.avi').createSync();

          final result = await dataSource.scanDirectory(tempDir.path);

          expect(result, isNotEmpty);
          expect(result.length, 3);
          expect(result.every((f) => f.status == MediaFileStatus.pending), isTrue);
        },
      );

      test(
        'Given directory with supported image files, When scanDirectory called, Then returns list of MediaFiles',
        () async {
          // Create test files
          File('${tempDir.path}/image1.jpg').createSync();
          File('${tempDir.path}/image2.png').createSync();
          File('${tempDir.path}/image3.heic').createSync();

          final result = await dataSource.scanDirectory(tempDir.path);

          expect(result, isNotEmpty);
          expect(result.length, 3);
          expect(result.every((f) => f.status == MediaFileStatus.pending), isTrue);
        },
      );

      test(
        'Given directory with mixed media files, When scanDirectory called, Then returns all supported files',
        () async {
          // Create test files
          File('${tempDir.path}/video.mp4').createSync();
          File('${tempDir.path}/image.jpg').createSync();
          File('${tempDir.path}/unsupported.txt').createSync();

          final result = await dataSource.scanDirectory(tempDir.path);

          expect(result.length, 2);
          expect(result.any((f) => f.path.contains('video.mp4')), isTrue);
          expect(result.any((f) => f.path.contains('image.jpg')), isTrue);
          expect(result.any((f) => f.path.contains('unsupported.txt')), isFalse);
        },
      );

      test(
        'Given directory with unsupported files, When scanDirectory called, Then filters them out',
        () async {
          // Create test files
          File('${tempDir.path}/document.pdf').createSync();
          File('${tempDir.path}/text.txt').createSync();
          File('${tempDir.path}/script.js').createSync();

          final result = await dataSource.scanDirectory(tempDir.path);

          expect(result, isEmpty);
        },
      );

      test(
        'Given empty directory, When scanDirectory called, Then returns empty list',
        () async {
          final result = await dataSource.scanDirectory(tempDir.path);

          expect(result, isEmpty);
        },
      );

      test(
        'Given directory with subdirectories, When scanDirectory called, Then does not scan recursively',
        () async {
          // Create subdirectory with file
          final subDir = Directory('${tempDir.path}/subdir')..createSync();
          File('${subDir.path}/video.mp4').createSync();
          File('${tempDir.path}/video.mp4').createSync();

          final result = await dataSource.scanDirectory(tempDir.path);

          // Should only find file in root, not in subdirectory
          expect(result.length, 1);
          expect(result.first.path, contains('video.mp4'));
          expect(result.first.path, isNot(contains('subdir')));
        },
      );

      test(
        'Given scanned files, When accessed, Then each has unique UUID',
        () async {
          File('${tempDir.path}/file1.mp4').createSync();
          File('${tempDir.path}/file2.mp4').createSync();
          File('${tempDir.path}/file3.mp4').createSync();

          final result = await dataSource.scanDirectory(tempDir.path);

          final ids = result.map((f) => f.id).toList();
          expect(ids.toSet().length, ids.length); // All IDs are unique
        },
      );

      test(
        'Given scanned files, When accessed, Then paths are absolute',
        () async {
          File('${tempDir.path}/video.mp4').createSync();

          final result = await dataSource.scanDirectory(tempDir.path);

          expect(path.isAbsolute(result.first.path), isTrue);
          expect(result.first.path, contains('video.mp4'));
        },
      );

      test(
        'Given non-existent directory, When scanDirectory called, Then throws FileSystemException',
        () async {
          final nonExistentDir = '${tempDir.path}/nonexistent';

          expect(
            () => dataSource.scanDirectory(nonExistentDir),
            throwsA(isA<FileSystemException>()),
          );
        },
      );

    });

    group('updateManifest', () {
      late File manifestFile;

      setUp(() {
        manifestFile = File('${tempDir.path}/manifest.json');
      });

      test(
        'Given valid manifest and completed files, When updateManifest called, Then updates manifest correctly',
        () async {
          // Create manifest
          final manifestData = {
            'exercises': [
              {'id': 'exercise1', 'video': '', 'image': ''},
              {'id': 'exercise2', 'video': '', 'image': ''},
            ],
          };
          await manifestFile.writeAsString(jsonEncode(manifestData));

          // Create completed files
          final files = [
            MediaFile(
              id: 'id1',
              path: '${tempDir.path}/exercise1.mp4',
              status: MediaFileStatus.completed,
              outputVideoPath: '${tempDir.path}/output/exercise1.mp4',
              outputImagePath: '${tempDir.path}/output/exercise1.jpg',
            ),
            MediaFile(
              id: 'id2',
              path: '${tempDir.path}/exercise2.mp4',
              status: MediaFileStatus.completed,
              outputVideoPath: '${tempDir.path}/output/exercise2.mp4',
            ),
          ];

          await dataSource.updateManifest(manifestFile.path, files);

          // Read and verify
          final content = await manifestFile.readAsString();
          final updated = jsonDecode(content) as Map<String, dynamic>;
          final exercises = updated['exercises'] as List<dynamic>;

          expect(exercises[0]['video'], 'assets/media/exercise1.mp4');
          expect(exercises[0]['image'], 'assets/media/exercise1.jpg');
          expect(exercises[1]['video'], 'assets/media/exercise2.mp4');
        },
      );

      test(
        'Given manifest with non-completed files, When updateManifest called, Then skips them',
        () async {
          final manifestData = {
            'exercises': [
              {'id': 'exercise1', 'video': '', 'image': ''},
            ],
          };
          await manifestFile.writeAsString(jsonEncode(manifestData));

          final files = [
            MediaFile(
              id: 'id1',
              path: '${tempDir.path}/exercise1.mp4',
              status: MediaFileStatus.pending, // Not completed
            ),
          ];

          await dataSource.updateManifest(manifestFile.path, files);

          final content = await manifestFile.readAsString();
          final updated = jsonDecode(content) as Map<String, dynamic>;
          final exercises = updated['exercises'] as List<dynamic>;

          expect(exercises[0]['video'], ''); // Not updated
        },
      );

      test(
        'Given files without matching exercise IDs, When updateManifest called, Then skips them',
        () async {
          final manifestData = {
            'exercises': [
              {'id': 'exercise1', 'video': '', 'image': ''},
            ],
          };
          await manifestFile.writeAsString(jsonEncode(manifestData));

          final files = [
            MediaFile(
              id: 'id1',
              path: '${tempDir.path}/unknown_exercise.mp4',
              status: MediaFileStatus.completed,
              outputVideoPath: '${tempDir.path}/output/unknown_exercise.mp4',
            ),
          ];

          await dataSource.updateManifest(manifestFile.path, files);

          final content = await manifestFile.readAsString();
          final updated = jsonDecode(content) as Map<String, dynamic>;
          final exercises = updated['exercises'] as List<dynamic>;

          expect(exercises[0]['video'], ''); // Not updated
        },
      );

      test(
        'Given non-existent manifest file, When updateManifest called, Then throws ManifestException',
        () async {
          final nonExistentManifest = '${tempDir.path}/nonexistent.json';

          expect(
            () => dataSource.updateManifest(nonExistentManifest, []),
            throwsA(isA<ManifestException>()),
          );
        },
      );

      test(
        'Given manifest without exercises key, When updateManifest called, Then throws ManifestException',
        () async {
          final invalidManifest = {'invalid': 'data'};
          await manifestFile.writeAsString(jsonEncode(invalidManifest));

          expect(
            () => dataSource.updateManifest(manifestFile.path, []),
            throwsA(isA<ManifestException>()),
          );
        },
      );

      test(
        'Given invalid JSON manifest, When updateManifest called, Then throws ManifestException',
        () async {
          await manifestFile.writeAsString('invalid json content');

          expect(
            () => dataSource.updateManifest(manifestFile.path, []),
            throwsA(isA<ManifestException>()),
          );
        },
      );

      test(
        'Given manifest update, When completed, Then uses atomic write (temp file + rename)',
        () async {
          final manifestData = {
            'exercises': [
              {'id': 'exercise1', 'video': '', 'image': ''},
            ],
          };
          await manifestFile.writeAsString(jsonEncode(manifestData));

          final files = [
            MediaFile(
              id: 'id1',
              path: '${tempDir.path}/exercise1.mp4',
              status: MediaFileStatus.completed,
              outputVideoPath: '${tempDir.path}/output/exercise1.mp4',
            ),
          ];

          await dataSource.updateManifest(manifestFile.path, files);

          // Verify temp file doesn't exist (was renamed)
          final tempFile = File('${manifestFile.path}.tmp');
          expect(tempFile.existsSync(), isFalse);

          // Verify original file exists and is updated
          expect(manifestFile.existsSync(), isTrue);
        },
      );
    });
  });
}
