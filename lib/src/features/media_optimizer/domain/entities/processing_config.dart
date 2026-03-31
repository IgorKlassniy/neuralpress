import '../../../../core/utils/command_parser.dart';

enum VideoCodec { h264, h265 }

enum VideoFormat { mp4, mov, avi, mkv, gif, mp3 }

enum ImageFormat { jpg, png, webp }

enum AudioChannels { mono, stereo }

class ProcessingConfig {
  final double crf;
  final int height;
  final int fps;
  final bool removeAudio;
  final String videoPreset;
  final int imageMaxWidth;
  final int imageQuality;
  final VideoCodec videoCodec;
  final VideoFormat? videoFormat;
  final ImageFormat? imageFormat;
  final ProcessingPreset? activePreset;
  final int? audioBitrate;
  final AudioChannels? audioChannels;
  final int? maxFileSizeMB;
  final String? outputDir;

  const ProcessingConfig({
    this.crf = 28.0,
    this.height = 480,
    this.fps = 24,
    this.removeAudio = true,
    this.videoPreset = 'medium',
    this.imageMaxWidth = 1080,
    this.imageQuality = 75,
    this.videoCodec = VideoCodec.h265,
    this.videoFormat,
    this.imageFormat,
    this.activePreset,
    this.audioBitrate,
    this.audioChannels,
    this.maxFileSizeMB,
    this.outputDir,
  });

  ProcessingConfig copyWith({
    double? crf,
    int? height,
    int? fps,
    bool? removeAudio,
    String? videoPreset,
    int? imageMaxWidth,
    int? imageQuality,
    VideoCodec? videoCodec,
    VideoFormat? videoFormat,
    ImageFormat? imageFormat,
    ProcessingPreset? activePreset,
    int? audioBitrate,
    AudioChannels? audioChannels,
    int? maxFileSizeMB,
    String? outputDir,
  }) {
    return ProcessingConfig(
      crf: crf ?? this.crf,
      height: height ?? this.height,
      fps: fps ?? this.fps,
      removeAudio: removeAudio ?? this.removeAudio,
      videoPreset: videoPreset ?? this.videoPreset,
      imageMaxWidth: imageMaxWidth ?? this.imageMaxWidth,
      imageQuality: imageQuality ?? this.imageQuality,
      videoCodec: videoCodec ?? this.videoCodec,
      videoFormat: videoFormat ?? this.videoFormat,
      imageFormat: imageFormat ?? this.imageFormat,
      activePreset: activePreset ?? this.activePreset,
      audioBitrate: audioBitrate ?? this.audioBitrate,
      audioChannels: audioChannels ?? this.audioChannels,
      maxFileSizeMB: maxFileSizeMB ?? this.maxFileSizeMB,
      outputDir: outputDir ?? this.outputDir,
    );
  }

  /// Backward compatibility: returns videoFormat for video files
  VideoFormat? get outputFormat => videoFormat;
}
