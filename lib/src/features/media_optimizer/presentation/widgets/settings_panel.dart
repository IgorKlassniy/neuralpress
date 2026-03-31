import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../../domain/entities/processing_config.dart';
import '../../../../core/utils/command_parser.dart';
import '../../../../core/providers/file_picker_provider.dart';

enum SettingsMode { image, video }

/// Sidebar widget for configuring processing settings.
class SettingsPanel extends ConsumerStatefulWidget {
  const SettingsPanel({super.key});

  @override
  ConsumerState<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends ConsumerState<SettingsPanel> {
  SettingsMode _selectedMode = SettingsMode.video;

  @override
  Widget build(BuildContext context) {
    final configAsync = ref.watch(processingConfigProvider);
    final notifier = ref.read(processingConfigProvider.notifier);

    return configAsync.when(
      data: (config) => _buildContent(context, config, notifier),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Error loading settings: $error'),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProcessingConfig config, ProcessingConfigNotifier notifier) {
    return Container(
      width: double.infinity, // Take full width of parent SizedBox
      color: Theme.of(context).colorScheme.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            
            // Preset Dropdown (moved from CommandBar)
            _buildPresetSelector(context, config, notifier),
            const SizedBox(height: 24),

            // Mode Switcher
            SegmentedButton<SettingsMode>(
              key: const Key('mode_switcher'),
              segments: const [
                ButtonSegment<SettingsMode>(
                  value: SettingsMode.video,
                  label: Text('Video'),
                  icon: Icon(Icons.videocam, size: 18),
                ),
                ButtonSegment<SettingsMode>(
                  value: SettingsMode.image,
                  label: Text('Image'),
                  icon: Icon(Icons.image, size: 18),
                ),
              ],
              selected: {_selectedMode},
              onSelectionChanged: (Set<SettingsMode> newSelection) {
                setState(() {
                  _selectedMode = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 24),

            // Conditional settings based on mode
            if (_selectedMode == SettingsMode.video) ...[
              // Video Codec Selector
              _buildSection(
                context,
                title: 'Video Codec',
                child: SegmentedButton<VideoCodec>(
                  key: const Key('video_codec_selector'),
                  segments: const [
                    ButtonSegment<VideoCodec>(
                      value: VideoCodec.h264,
                      label: Text('H.264'),
                    ),
                    ButtonSegment<VideoCodec>(
                      value: VideoCodec.h265,
                      label: Text('H.265'),
                    ),
                  ],
                  selected: {config.videoCodec},
                  onSelectionChanged: (Set<VideoCodec> newSelection) {
                    notifier.updateVideoCodec(newSelection.first);
                  },
                ),
              ),

            const SizedBox(height: 24),

            // Output Container
            _buildSection(
              context,
              title: 'Output Container',
              child: DropdownButton<VideoFormat>(
                key: const Key('video_format_dropdown'),
                value: config.videoFormat ?? VideoFormat.mp4,
                isExpanded: true,
                menuMaxHeight: 300,
                items: VideoFormat.values.map((format) {
                  return DropdownMenuItem<VideoFormat>(
                    value: format,
                    child: Text(_getVideoFormatName(format)),
                  );
                }).toList(),
                onChanged: (format) {
                  if (format != null) {
                    notifier.updateVideoFormat(format);
                  }
                },
              ),
            ),

            const SizedBox(height: 24),

            // Video Quality (CRF)
            _buildSection(
              context,
              title: 'Video Quality (CRF)',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CRF: ${config.crf.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        config.crf <= 22
                            ? 'High Quality'
                            : config.crf <= 28
                                ? 'Balanced'
                                : 'Smaller Size',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Slider(
                    key: const Key('crf_slider'),
                    value: config.crf,
                    min: 18,
                    max: 35,
                    divisions: 17,
                    label: config.crf.toStringAsFixed(0),
                    onChanged: (value) => notifier.updateCrf(value),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Resolution
            _buildSection(
              context,
              title: 'Target Height',
              child: DropdownButton<int>(
                key: const Key('height_dropdown'),
                value: config.height,
                isExpanded: true,
                menuMaxHeight: 300,
                items: const [
                  DropdownMenuItem(value: 480, child: Text('480p')),
                  DropdownMenuItem(value: 720, child: Text('720p')),
                  DropdownMenuItem(value: 1080, child: Text('1080p')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    notifier.updateHeight(value);
                  }
                },
              ),
            ),

            const SizedBox(height: 24),

            // FPS
            _buildSection(
              context,
              title: 'Frames Per Second',
              child: DropdownButton<int>(
                key: const Key('fps_dropdown'),
                value: config.fps,
                isExpanded: true,
                menuMaxHeight: 300,
                items: const [
                  DropdownMenuItem(value: 15, child: Text('15 fps')),
                  DropdownMenuItem(value: 24, child: Text('24 fps')),
                  DropdownMenuItem(value: 30, child: Text('30 fps')),
                  DropdownMenuItem(value: 60, child: Text('60 fps')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    notifier.updateFps(value);
                  }
                },
              ),
            ),

            const SizedBox(height: 24),

            // Audio
            _buildSection(
              context,
              title: 'Audio',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                key: const Key('remove_audio_switch'),
                value: config.removeAudio,
                onChanged: notifier.toggleAudio,
                title: const Text('Remove Audio'),
                contentPadding: EdgeInsets.zero,
              ),
                  if (!config.removeAudio) ...[
                    const SizedBox(height: 16),
                    // Audio Bitrate
                    Text(
                      'Audio Bitrate: ${config.audioBitrate ?? 192}k',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            key: const Key('audio_bitrate_slider'),
                            value: (config.audioBitrate ?? 192).toDouble(),
                            min: 64,
                            max: 320,
                            divisions: 8,
                            label: '${config.audioBitrate ?? 192}k',
                            onChanged: (value) => notifier.updateAudioBitrate(value.toInt()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 60,
                          child: _buildValueInput(
                            context,
                            key: const Key('audio_bitrate_input'),
                            value: '${config.audioBitrate ?? 192}',
                            onSubmitted: (value) {
                              final bitrate = int.tryParse(value);
                              if (bitrate != null && bitrate >= 64 && bitrate <= 320) {
                                notifier.updateAudioBitrate(bitrate);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Audio Channels
                    SegmentedButton<AudioChannels?>(
                      key: const Key('audio_channels_selector'),
                      segments: const [
                        ButtonSegment<AudioChannels?>(
                          value: AudioChannels.mono,
                          label: Text('Mono'),
                        ),
                        ButtonSegment<AudioChannels?>(
                          value: AudioChannels.stereo,
                          label: Text('Stereo'),
                        ),
                      ],
                      selected: {config.audioChannels ?? AudioChannels.stereo},
                      onSelectionChanged: (Set<AudioChannels?> newSelection) {
                        notifier.updateAudioChannels(newSelection.first ?? AudioChannels.stereo);
                      },
                    ),
                  ],
                ],
              ),
            ),
            ] else if (_selectedMode == SettingsMode.image) ...[
              // Image Max Width
              _buildSection(
                context,
                title: 'Max Width',
                child: DropdownButton<int>(
                  key: const Key('image_max_width_dropdown'),
                  value: config.imageMaxWidth,
                  isExpanded: true,
                  menuMaxHeight: 300,
                  items: const [
                    DropdownMenuItem(value: 512, child: Text('512px')),
                    DropdownMenuItem(value: 800, child: Text('800px')),
                    DropdownMenuItem(value: 1080, child: Text('1080px')),
                    DropdownMenuItem(value: 1920, child: Text('1920px')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      notifier.updateMaxImageWidth(value);
                    }
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Image Format
              _buildSection(
                context,
                title: 'Image Format',
                child: DropdownButton<ImageFormat>(
                  key: const Key('image_format_dropdown'),
                  value: config.imageFormat ?? ImageFormat.webp,
                  isExpanded: true,
                  menuMaxHeight: 300,
                  items: ImageFormat.values.map((format) {
                    return DropdownMenuItem<ImageFormat>(
                      value: format,
                      child: Text(_getImageFormatName(format)),
                    );
                  }).toList(),
                  onChanged: (format) {
                    if (format != null) {
                      notifier.updateImageFormat(format);
                    }
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Image Quality
              _buildSection(
                context,
                title: 'Image Quality',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Quality: ${config.imageQuality}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          config.imageQuality >= 90
                              ? 'High'
                              : config.imageQuality >= 75
                                  ? 'Balanced'
                                  : 'Smaller Size',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            key: const Key('image_quality_slider'),
                            value: config.imageQuality.toDouble(),
                            min: 0,
                            max: 100,
                            divisions: 100,
                            label: config.imageQuality.toString(),
                            onChanged: (value) => notifier.updateImageQuality(value.toInt()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),
            Divider(color: Theme.of(context).dividerColor),
            const SizedBox(height: 24),

            // Output Directory (always visible)
            _buildSection(
              context,
              title: 'Output Directory',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (config.outputDir != null && config.outputDir!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        key: const Key('output_directory_path'),
                        _truncatePath(config.outputDir!),
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Not set',
                        key: const Key('output_directory_path'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ),
                  ElevatedButton.icon(
                    key: const Key('select_output_folder_button'),
                    onPressed: () async {
                      final filePickerService = ref.read(filePickerServiceProvider);
                      final result = await filePickerService.pickDirectory();
                      if (result != null) {
                        notifier.setOutputDir(result);
                      }
                    },
                    icon: const Icon(Icons.folder_open),
                    label: const Text('Select Folder'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  String _truncatePath(String path) {
    if (path.length <= 40) return path;
    return '...${path.substring(path.length - 37)}';
  }

  Widget _buildPresetSelector(BuildContext context, ProcessingConfig config, ProcessingConfigNotifier notifier) {
    // Use config's activePreset as the source of truth
    final currentPreset = config.activePreset ?? ProcessingPreset.none;

    return _buildSection(
      context,
      title: 'Preset',
      child: DropdownButton<ProcessingPreset>(
        key: const Key('preset_dropdown'),
        value: currentPreset == ProcessingPreset.none ? null : currentPreset,
        isExpanded: true,
        menuMaxHeight: 300,
        hint: const Text('Select preset...'),
        items: CommandParser.availablePresets.map((preset) {
          return DropdownMenuItem<ProcessingPreset>(
            value: preset == ProcessingPreset.none ? null : preset,
            child: Text(CommandParser.getPresetName(preset)),
          );
        }).toList(),
        onChanged: (preset) {
          if (preset == null || preset == ProcessingPreset.none) {
            // Create a config with no preset
            final clearedConfig = config.copyWith(activePreset: ProcessingPreset.none);
            notifier.applyPreset(clearedConfig);
            return;
          }

          final newConfig = CommandParser.applyPreset(preset, config);
          notifier.applyPreset(newConfig);
          
          // Auto-switch to appropriate tab based on preset type
          final isImagePreset = preset == ProcessingPreset.mobileAssets || 
                                preset == ProcessingPreset.icon;
          if (isImagePreset && _selectedMode != SettingsMode.image) {
            setState(() {
              _selectedMode = SettingsMode.image;
            });
          }
        },
      ),
    );
  }

  String _getVideoFormatName(VideoFormat format) {
    switch (format) {
      case VideoFormat.mp4:
        return 'MP4';
      case VideoFormat.mov:
        return 'MOV';
      case VideoFormat.avi:
        return 'AVI';
      case VideoFormat.mkv:
        return 'MKV';
      case VideoFormat.gif:
        return 'GIF';
      case VideoFormat.mp3:
        return 'MP3';
    }
  }

  String _getImageFormatName(ImageFormat format) {
    switch (format) {
      case ImageFormat.jpg:
        return 'JPG';
      case ImageFormat.png:
        return 'PNG';
      case ImageFormat.webp:
        return 'WebP';
    }
  }

  Widget _buildValueInput(BuildContext context, {Key? key, required String value, required Function(String) onSubmitted}) {
    return TextFormField(
      key: key,
      initialValue: value,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      onFieldSubmitted: onSubmitted,
    );
  }
}
