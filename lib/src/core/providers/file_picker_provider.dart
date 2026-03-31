import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/file_picker_service.dart';
import '../services/file_picker_service_impl.dart';

/// Provider for [FilePickerService].
/// 
/// By default, returns [FilePickerServiceImpl] which uses the real file_picker package.
/// In tests, this can be overridden with [MockFilePickerService] to avoid opening native dialogs.
final filePickerServiceProvider = Provider<FilePickerService>((ref) {
  return FilePickerServiceImpl();
});
