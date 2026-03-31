/// Abstract service for file and directory picking operations.
/// 
/// This interface allows for dependency injection and mocking in tests,
/// enabling E2E tests to bypass native file picker dialogs.
abstract class FilePickerService {
  /// Picks one or more files based on the provided parameters.
  /// 
  /// [allowMultiple] - Whether to allow selecting multiple files.
  /// [allowedExtensions] - List of allowed file extensions (without the dot, e.g., ['mp4', 'jpg']).
  /// 
  /// Returns a list of file paths if files were selected, or null if the user cancelled.
  Future<List<String>?> pickFiles({
    required bool allowMultiple,
    required List<String> allowedExtensions,
  });

  /// Picks a directory.
  /// 
  /// Returns the directory path if a directory was selected, or null if the user cancelled.
  Future<String?> pickDirectory();
}
