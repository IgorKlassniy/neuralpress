import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:neuralpress/src/core/services/file_picker_service.dart';

/// Mock implementation of [FilePickerService] for testing.
/// 
/// Returns hardcoded test file paths without opening native file picker dialogs.
/// This allows E2E tests to run without user interaction.
class MockFilePickerService implements FilePickerService {
  /// Default test file path used by pickFiles().
  /// Uses absolute path to ensure file is found regardless of working directory.
  /// 
  /// Note: This creates an empty file. For tests that require actual video processing,
  /// a real video file should be placed in test_assets/sample.mp4 manually.
  static String get defaultTestFile {
    final currentDir = Directory.current.path;
    final testFile = p.join(currentDir, 'test_assets', 'sample.mp4');
    final file = File(testFile);
    
    // Create test file if it doesn't exist
    if (!file.existsSync()) {
      // Create directory first
      file.parent.createSync(recursive: true);
      
      // Create an empty file as placeholder
      // For actual processing tests, a real MP4 file should be placed here manually
      file.createSync();
    }
    return testFile;
  }
  
  /// Default test directory path used by pickDirectory().
  static String get defaultTestDirectory {
    final currentDir = Directory.current.path;
    final testDir = p.join(currentDir, 'test_assets');
    // Create test directory if it doesn't exist
    final dir = Directory(testDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return testDir;
  }

  /// Whether pickFiles() should return null (simulating user cancellation).
  bool shouldReturnNullForFiles = false;

  /// Whether pickDirectory() should return null (simulating user cancellation).
  bool shouldReturnNullForDirectory = false;

  /// Custom list of files to return (for multiple file tests).
  /// If null, uses defaultTestFile.
  List<String>? customFiles;

  @override
  Future<List<String>?> pickFiles({
    required bool allowMultiple,
    required List<String> allowedExtensions,
  }) async {
    if (shouldReturnNullForFiles) {
      return null;
    }

    if (customFiles != null) {
      return customFiles;
    }

    if (allowMultiple) {
      return [defaultTestFile];
    } else {
      return [defaultTestFile];
    }
  }

  @override
  Future<String?> pickDirectory() async {
    if (shouldReturnNullForDirectory) {
      return null;
    }

    return defaultTestDirectory;
  }
}
