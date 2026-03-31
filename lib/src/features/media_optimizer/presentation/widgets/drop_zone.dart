import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:path/path.dart' as path;
import '../../../../core/utils/constants.dart';
import '../../../../core/providers/file_picker_provider.dart';
import '../providers/media_controller.dart';
import '../providers/file_queue_provider.dart';
import '../../domain/entities/media_file.dart';

/// Widget for drag-and-drop file processing with queue display.
class DropZone extends ConsumerStatefulWidget {
  const DropZone({super.key});

  @override
  ConsumerState<DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends ConsumerState<DropZone> {
  bool _isDragging = false;

  bool _isProcessing(AsyncValue<void> state) {
    return state.isLoading;
  }

  void _processFiles(List<String> filePaths) {
    ref.read(mediaControllerProvider.notifier).processFiles(filePaths);
  }

  Future<void> _browseFiles() async {
    final filePickerService = ref.read(filePickerServiceProvider);
    final filePaths = await filePickerService.pickFiles(
      allowMultiple: true,
      allowedExtensions: [
        ...supportedVideoExtensions.map((e) => e.substring(1)),
        ...supportedImageExtensions.map((e) => e.substring(1)),
      ],
    );

    if (filePaths != null && filePaths.isNotEmpty) {
      _processFiles(filePaths);
    }
  }

  IconData _getFileIcon(String filename) {
    final ext = filename.toLowerCase();
    if (ext.endsWith('.mp4') || ext.endsWith('.mov') || ext.endsWith('.avi')) {
      return Icons.videocam;
    } else if (ext.endsWith('.png') || ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.webp')) {
      return Icons.image;
    }
    return Icons.insert_drive_file;
  }

  Color _getStatusColor(MediaFileStatus status) {
    switch (status) {
      case MediaFileStatus.pending:
        return Colors.grey;
      case MediaFileStatus.processing:
        return Colors.blue;
      case MediaFileStatus.completed:
        return Colors.green;
      case MediaFileStatus.failed:
        return Colors.red;
    }
  }

  String _getStatusText(MediaFileStatus status) {
    switch (status) {
      case MediaFileStatus.pending:
        return 'Pending';
      case MediaFileStatus.processing:
        return 'Processing...';
      case MediaFileStatus.completed:
        return 'Completed';
      case MediaFileStatus.failed:
        return 'Failed';
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaState = ref.watch(mediaControllerProvider);
    final isProcessing = _isProcessing(mediaState);
    final queue = ref.watch(fileQueueProvider);

    return DropTarget(
      onDragDone: (details) {
        if (isProcessing) return;

        final filePaths = details.files
            .map((file) => file.path)
            .where((path) => path != null)
            .cast<String>()
            .toList();

        if (filePaths.isNotEmpty) {
          _processFiles(filePaths);
        }
      },
      onDragEntered: (_) {
        setState(() => _isDragging = true);
      },
      onDragExited: (_) {
        setState(() => _isDragging = false);
      },
      child: Container(
        key: const Key('drop_zone_container'),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(
            color: _isDragging
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
            width: _isDragging ? 3 : 2,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: queue.isEmpty
            ? _buildEmptyState(context, isProcessing)
            : _buildQueueView(context, queue, isProcessing),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isProcessing) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_upload,
            size: 64,
            color: isProcessing
                ? Colors.grey
                : _isDragging
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            isProcessing
                ? 'Processing files...'
                : 'Drag & drop video/image files here',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: isProcessing
                      ? Colors.grey
                      : Theme.of(context).colorScheme.onSurface,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'or click to browse',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('browse_files_button'),
            onPressed: isProcessing ? null : _browseFiles,
            icon: const Icon(Icons.folder_open),
            label: const Text('Browse Files'),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueView(BuildContext context, List<QueuedFile> queue, bool isProcessing) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Queue (${queue.length} file${queue.length == 1 ? '' : 's'})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Row(
                children: [
                  // Clear button
                  if (queue.isNotEmpty && !isProcessing)
                    TextButton.icon(
                      key: const Key('clear_queue_button'),
                      onPressed: () {
                        ref.read(fileQueueProvider.notifier).clear();
                      },
                      icon: const Icon(Icons.clear_all, size: 18),
                      label: const Text('Clear'),
                    ),
                ],
              ),
            ],
          ),
        ),
        // File list
        Expanded(
          child: ListView.builder(
            key: const Key('file_queue_listview'),
            padding: const EdgeInsets.all(8),
            itemCount: queue.length,
            itemBuilder: (context, index) {
              final file = queue[index];
              return _buildFileItem(context, file);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFileItem(BuildContext context, QueuedFile file) {
    final statusColor = _getStatusColor(file.status);
    final hasResults = file.status == MediaFileStatus.completed &&
        file.originalSizeBytes != null &&
        file.compressedSizeBytes != null;
    
    // Sanitize filename for key
    final sanitizedFilename = file.filename.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

    return Card(
      key: Key('file_item_$sanitizedFilename'),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getFileIcon(file.filename),
                  size: 24,
                  color: statusColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    file.filename,
                    style: Theme.of(context).textTheme.bodyLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                // Open in folder button (only for completed files with output path)
                if (file.status == MediaFileStatus.completed && file.outputPath != null)
                  IconButton(
                    key: Key('open_file_folder_$sanitizedFilename'),
                    icon: const Icon(Icons.folder_open, size: 20),
                    tooltip: 'Open in folder',
                    onPressed: () => _openFileInFolder(file.outputPath!),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: statusColor, width: 1),
                  ),
                  child: Text(
                    _getStatusText(file.status),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (file.status == MediaFileStatus.processing) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            if (hasResults) ...[
              const SizedBox(height: 8),
              _buildResultCard(context, file),
            ],
            if (file.status == MediaFileStatus.failed && file.errorMessage != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 16, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        file.errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, QueuedFile file) {
    final savings = file.savingsPercentage;
    final originalSize = QueuedFile.formatBytes(file.originalSizeBytes!);
    final compressedSize = QueuedFile.formatBytes(file.compressedSizeBytes!);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Before: $originalSize',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'After: $compressedSize',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                ),
              ],
            ),
          ),
          if (savings != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '-${savings.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Opens a file in the system file manager (Windows Explorer / macOS Finder)
  Future<void> _openFileInFolder(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return;
      }

      final absolutePath = path.absolute(filePath);

      if (Platform.isWindows) {
        // Windows: explorer /select,"file_path"
        await Process.run(
          'explorer',
          ['/select,', absolutePath],
          runInShell: true,
        );
      } else if (Platform.isMacOS) {
        // macOS: open -R "file_path"
        await Process.run(
          'open',
          ['-R', absolutePath],
        );
      } else if (Platform.isLinux) {
        // Linux: xdg-open with parent directory
        final parentDir = path.dirname(absolutePath);
        await Process.run(
          'xdg-open',
          [parentDir],
        );
      }
    } catch (e) {
      // Silently fail - user can manually navigate if needed
      debugPrint('Failed to open file in folder: $e');
    }
  }
}
