import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/logs_provider.dart';

/// Terminal-style log console widget.
class LogConsole extends ConsumerStatefulWidget {
  const LogConsole({super.key});

  @override
  ConsumerState<LogConsole> createState() => _LogConsoleState();
}

class _LogConsoleState extends ConsumerState<LogConsole> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _copyLogsToClipboard(BuildContext context, List<String> logs) async {
    if (logs.isEmpty) return;
    
    final allLogs = logs.join('\n');
    await Clipboard.setData(ClipboardData(text: allLogs));
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Logs copied to clipboard'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.green.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(logProvider);

    // Auto-scroll when logs change
    ref.listen(logProvider, (previous, next) {
      if (previous != null && next.length > previous.length) {
        _scrollToBottom();
      }
    });

    return Container(
      height: 200,
      color: const Color(0xFF000000),
      child: Column(
        children: [
          // Header with copy button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: const Color(0xFF1A1A1A),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Logs',
                  style: TextStyle(
                    color: Colors.green.shade300,
                    fontFamily: 'Courier New',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (logs.isNotEmpty)
                  IconButton(
                    key: const Key('copy_logs_button'),
                    icon: Icon(
                      Icons.copy,
                      size: 16,
                      color: Colors.green.shade300,
                    ),
                    tooltip: 'Copy all logs',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _copyLogsToClipboard(context, logs),
                  ),
              ],
            ),
          ),
          // Logs content
          Expanded(
      child: logs.isEmpty
          ? Center(
              child: Text(
                'No logs yet',
                style: TextStyle(
                  color: Colors.green.shade300,
                  fontFamily: 'Courier New',
                  fontSize: 12,
                ),
              ),
            )
          : ListView.builder(
              key: const Key('logs_listview'),
              controller: _scrollController,
              padding: const EdgeInsets.all(8),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                      return GestureDetector(
                        onLongPress: () async {
                          // Copy single log line on long press
                          await Clipboard.setData(ClipboardData(text: logs[index]));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Log line copied'),
                                duration: const Duration(seconds: 1),
                                backgroundColor: Colors.green.shade700,
                              ),
                            );
                          }
                        },
                        child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    logs[index],
                    style: TextStyle(
                      color: Colors.green.shade300,
                      fontFamily: 'Courier New',
                      fontSize: 12,
                            ),
                    ),
                  ),
                );
              },
                  ),
          ),
        ],
            ),
    );
  }
}
