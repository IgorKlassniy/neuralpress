import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/constants.dart';
import '../providers/media_controller.dart';
import '../widgets/settings_panel.dart';
import '../widgets/drop_zone.dart';
import '../widgets/log_console.dart';

/// Main application page with complete layout.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaState = ref.watch(mediaControllerProvider);
    final isProcessing = mediaState.isLoading;

    return Scaffold(
      appBar: AppBar(
        key: const Key('app_bar'),
        title: const Text(appTitle),
        bottom: isProcessing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Settings Panel (left sidebar) - fixed width, no shrinking
                    const SizedBox(
                      width: 300,
                      child: SettingsPanel(),
                    ),
                    // Main content area
                    Expanded(
                      child: Column(
                        children: [
                        // Drop Zone (expanded)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: const DropZone(),
                          ),
                        ),
                        // Log Console (fixed height)
                        const LogConsole(),
                      ],
                      ),
                    ),
                  ],
                ),
                // Processing overlay
                if (isProcessing)
                  Container(
                    key: const Key('processing_overlay'),
                    color: Colors.black.withOpacity(0.5),
                    child: Stack(
                      children: [
                        Center(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Processing files...',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Cancel button in top-right corner
                        Positioned(
                          top: 16,
                          right: 16,
                          child: FilledButton.icon(
                            key: const Key('cancel_overlay_button'),
                            onPressed: () {
                              ref.read(mediaControllerProvider.notifier).cancelProcessing();
                            },
                            icon: const Icon(Icons.cancel, size: 18),
                            label: const Text('Cancel'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).dividerColor,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Engineered by Ihor Tereshchenko',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
