import 'package:file_picker/file_picker.dart';
import 'file_picker_service.dart';

/// Real implementation of [FilePickerService] that uses the file_picker package.
class FilePickerServiceImpl implements FilePickerService {
  @override
  Future<List<String>?> pickFiles({
    required bool allowMultiple,
    required List<String> allowedExtensions,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: allowMultiple,
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );

    if (result == null || result.paths.isEmpty) {
      return null;
    }

    return result.paths.whereType<String>().toList();
  }

  @override
  Future<String?> pickDirectory() async {
    return await FilePicker.platform.getDirectoryPath();
  }
}
