import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/command_parser.dart';
import '../providers/settings_provider.dart';

/// Command bar widget for applying processing presets via dropdown.
class CommandBar extends ConsumerStatefulWidget {
  const CommandBar({super.key});

  @override
  ConsumerState<CommandBar> createState() => _CommandBarState();
}

class _CommandBarState extends ConsumerState<CommandBar> {
  ProcessingPreset? _selectedPreset;

  void _applyPreset(ProcessingPreset? preset) {
    if (preset == null || preset == ProcessingPreset.none) {
      setState(() {
        _selectedPreset = ProcessingPreset.none;
      });
      return;
    }

    final currentConfigAsync = ref.read(processingConfigProvider);
    currentConfigAsync.whenData((currentConfig) {
      final newConfig = CommandParser.applyPreset(preset, currentConfig);

      // Always apply the preset to ensure all settings are correctly set
      ref.read(processingConfigProvider.notifier).applyPreset(newConfig);

      // Update selected preset
      setState(() {
        _selectedPreset = preset;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.tune,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            'Preset:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            child: DropdownButton<ProcessingPreset>(
              value: _selectedPreset,
              isExpanded: true,
              hint: const Text('Select preset...'),
              items: CommandParser.availablePresets.map((preset) {
                return DropdownMenuItem<ProcessingPreset>(
                  value: preset,
                  child: Text(CommandParser.getPresetName(preset)),
                );
              }).toList(),
              onChanged: (preset) {
                _applyPreset(preset);
              },
            ),
          ),
        ],
      ),
    );
  }
}
