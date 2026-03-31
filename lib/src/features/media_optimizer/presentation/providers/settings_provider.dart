import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/utils/command_parser.dart';
import '../../domain/entities/processing_config.dart';

part 'settings_provider.g.dart';

/// Notifier for managing processing configuration settings.
@riverpod
class ProcessingConfigNotifier extends _$ProcessingConfigNotifier {
  @override
  Future<ProcessingConfig> build() async {
    // Try to get Downloads directory as default
    String? defaultOutputDir;
    try {
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir != null) {
        defaultOutputDir = downloadsDir.path;
      }
    } catch (e) {
      // If Downloads directory can't be accessed, leave it null
      // User can still set it manually
    }

    return ProcessingConfig(
      crf: defaultCrf,
      height: defaultHeight,
      fps: defaultFps,
      removeAudio: true,
      videoFormat: VideoFormat.mp4,
      imageFormat: ImageFormat.webp,
      outputDir: defaultOutputDir,
    );
  }

  /// Updates the CRF (Constant Rate Factor) value.
  /// Range: 18-35 (lower = better quality, larger file size).
  /// Resets active preset to None when called.
  void updateCrf(double value) {
    state = state.whenData((config) => config.copyWith(
      crf: value.clamp(18.0, 35.0),
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the target video height in pixels.
  /// Resets active preset to None when called.
  void updateHeight(int value) {
    state = state.whenData((config) => config.copyWith(
      height: value,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the frames per second.
  /// Resets active preset to None when called.
  void updateFps(int value) {
    state = state.whenData((config) => config.copyWith(
      fps: value,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Toggles audio removal.
  /// Resets active preset to None when called.
  void toggleAudio(bool value) {
    state = state.whenData((config) => config.copyWith(
      removeAudio: value,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Sets the output directory path.
  void setOutputDir(String path) {
    state = state.whenData((config) => config.copyWith(outputDir: path));
  }

  /// Updates the maximum image width for WebP conversion.
  /// Resets active preset to None when called.
  void updateMaxImageWidth(int value) {
    state = state.whenData((config) => config.copyWith(
      imageMaxWidth: value,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the image quality for WebP conversion.
  /// Range: 0-100 (higher = better quality, larger file size).
  /// Resets active preset to None when called.
  void updateImageQuality(int value) {
    state = state.whenData((config) => config.copyWith(
      imageQuality: value.clamp(0, 100),
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Applies a preset configuration (used by command bar).
  /// Sets the active preset to the applied preset.
  void applyPreset(ProcessingConfig presetConfig) {
    state = AsyncValue.data(presetConfig);
  }

  /// Updates the video codec (H.264 or H.265).
  /// Resets active preset to None when called.
  void updateVideoCodec(VideoCodec codec) {
    state = state.whenData((config) => config.copyWith(
      videoCodec: codec,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the video output format (MP4, MOV, AVI, MKV, GIF, MP3).
  /// Resets active preset to None when called.
  void updateVideoFormat(VideoFormat format) {
    state = state.whenData((config) => config.copyWith(
      videoFormat: format,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the image output format (JPG, PNG, WebP).
  /// Resets active preset to None when called.
  void updateImageFormat(ImageFormat format) {
    state = state.whenData((config) => config.copyWith(
      imageFormat: format,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the audio bitrate in kbps.
  /// Range: 64-320 kbps.
  /// Resets active preset to None when called.
  void updateAudioBitrate(int bitrate) {
    state = state.whenData((config) => config.copyWith(
      audioBitrate: bitrate.clamp(64, 320),
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the audio channels (mono or stereo).
  /// Resets active preset to None when called.
  void updateAudioChannels(AudioChannels channels) {
    state = state.whenData((config) => config.copyWith(
      audioChannels: channels,
      activePreset: ProcessingPreset.none,
    ));
  }

  /// Updates the maximum file size in MB (for size-limited compression).
  /// Set to null to disable size limiting.
  /// Resets active preset to None when called.
  void updateMaxFileSize(int? sizeMB) {
    state = state.whenData((config) => config.copyWith(
      maxFileSizeMB: sizeMB,
      activePreset: ProcessingPreset.none,
    ));
  }
}
