import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'logs_provider.g.dart';

/// Maximum number of log entries to keep in memory.
const int _maxLogEntries = 1000;

/// Notifier for managing application logs.
@riverpod
class LogNotifier extends _$LogNotifier {
  @override
  List<String> build() => [];

  /// Adds a timestamped log entry.
  /// Automatically limits the list to the last [_maxLogEntries] entries.
  void addLog(String message) {
    final now = DateTime.now();
    final timestamp = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
    final logEntry = '[$timestamp] $message';

    final updatedLogs = [...state, logEntry];

    // Limit to last _maxLogEntries entries
    if (updatedLogs.length > _maxLogEntries) {
      state = updatedLogs.sublist(updatedLogs.length - _maxLogEntries);
    } else {
      state = updatedLogs;
    }
  }

  /// Clears all logs.
  void clear() {
    state = [];
  }
}
