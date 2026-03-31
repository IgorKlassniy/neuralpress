import '../../features/media_optimizer/domain/entities/processing_config.dart';

/// Available processing presets.
enum ProcessingPreset {
  none,
  whatsapp,
  socialMedia,
  webBackground,
  gifAnimation,
  audioOnly,
  archive,
  mobileAssets,
  icon,
}

/// Parser for command bar input that applies presets to ProcessingConfig.
class CommandParser {
  /// List of all available presets with their display names.
  static const List<ProcessingPreset> availablePresets = [
    ProcessingPreset.none,
    ProcessingPreset.whatsapp,
    ProcessingPreset.socialMedia,
    ProcessingPreset.webBackground,
    ProcessingPreset.gifAnimation,
    ProcessingPreset.audioOnly,
    ProcessingPreset.archive,
    ProcessingPreset.mobileAssets,
    ProcessingPreset.icon,
  ];

  /// Gets the display name for a preset.
  static String getPresetName(ProcessingPreset preset) {
    switch (preset) {
      case ProcessingPreset.none:
        return 'None';
      case ProcessingPreset.whatsapp:
        return 'WhatsApp / Discord';
      case ProcessingPreset.socialMedia:
        return 'Social Media (Instagram/TikTok)';
      case ProcessingPreset.webBackground:
        return 'Web Background';
      case ProcessingPreset.gifAnimation:
        return 'GIF Animation';
      case ProcessingPreset.audioOnly:
        return 'Audio Only (MP3)';
      case ProcessingPreset.archive:
        return 'Archive (H.265)';
      case ProcessingPreset.mobileAssets:
        return 'Mobile Assets';
      case ProcessingPreset.icon:
        return 'Icon';
    }
  }

  /// Applies a preset to the current configuration.
  /// Returns the updated ProcessingConfig.
  static ProcessingConfig applyPreset(
    ProcessingPreset preset,
    ProcessingConfig currentConfig,
  ) {
    switch (preset) {
      case ProcessingPreset.none:
        // Return current config unchanged
        return currentConfig;
      
      case ProcessingPreset.whatsapp:
        // WhatsApp / Discord (8-16MB Limit)
        // Optimized for both video and images to fit messenger limits
        return currentConfig.copyWith(
          // Video settings
          videoCodec: VideoCodec.h264,
          videoFormat: VideoFormat.mp4,
          imageFormat: ImageFormat.webp,
          activePreset: preset,
          height: 720,
          crf: 30.0,
          fps: 24,
          audioBitrate: 128,
          audioChannels: AudioChannels.mono,
          maxFileSizeMB: 15,
          removeAudio: false,
          // Image settings
          imageMaxWidth: 1080, // Good for modern smartphones, not too small like 512px
          imageQuality: 75, // Balanced quality/size for messenger sharing
        );
      
      case ProcessingPreset.socialMedia:
        // Social Media Best (Instagram/TikTok)
        // Optimized for both video and images for high-quality social media posts
        return currentConfig.copyWith(
          // Video settings
          videoCodec: VideoCodec.h264,
          videoFormat: VideoFormat.mp4,
          imageFormat: ImageFormat.webp,
          activePreset: preset,
          height: 1080,
          crf: 23.0,
          fps: 30,
          audioBitrate: 192,
          audioChannels: AudioChannels.stereo,
          removeAudio: false,
          maxFileSizeMB: null, // No size limit for social media
          // Image settings (Instagram Feed/Stories standard is 1080px)
          imageMaxWidth: 1080, // Native resolution for Instagram/TikTok, not 512px
          imageQuality: 85, // High quality for social media (slightly higher than WhatsApp)
        );
      
      case ProcessingPreset.webBackground:
        // Web Background (Hero Video)
        return currentConfig.copyWith(
          videoCodec: VideoCodec.h264,
          videoFormat: VideoFormat.mp4,
          activePreset: preset,
          height: 720,
          crf: 33.0,
          fps: 24,
          removeAudio: true,
          audioBitrate: null, // No audio
          audioChannels: null, // No audio
          maxFileSizeMB: null, // No size limit
        );
      
      case ProcessingPreset.gifAnimation:
        // GIF Animation (Demo Mode)
        return currentConfig.copyWith(
          videoCodec: VideoCodec.h264, // Not used for GIF, but set for consistency
          videoFormat: VideoFormat.gif,
          activePreset: preset,
          height: 480,
          crf: 28.0, // Not used for GIF, but set for consistency
          fps: 15,
          removeAudio: true, // GIFs typically don't have audio
          audioBitrate: null,
          audioChannels: null,
          maxFileSizeMB: null,
        );
      
      case ProcessingPreset.audioOnly:
        // Audio Only (Podcast/Lecture)
        // CRITICAL: removeAudio MUST be false - we need the audio stream!
        return currentConfig.copyWith(
          videoCodec: VideoCodec.h264, // Not used for audio extraction, but set for consistency
          videoFormat: VideoFormat.mp3,
          activePreset: preset,
          height: 480, // Not used for audio, but set for consistency
          crf: 28.0, // Not used for audio, but set for consistency
          fps: 24, // Not used for audio, but set for consistency
          removeAudio: false, // MUST be false - we're extracting audio, not removing it!
          audioBitrate: 192,
          audioChannels: AudioChannels.stereo,
          maxFileSizeMB: null, // No size limit for audio
        );
      
      case ProcessingPreset.archive:
        // Archive (H.265 Max Compression)
        // Optimized for long-term storage: maximum compression while preserving motion smoothness
        return currentConfig.copyWith(
          videoCodec: VideoCodec.h265,
          videoFormat: VideoFormat.mp4,
          activePreset: preset,
          height: 1080,
          crf: 28.0, // Space saver: slightly softer but significantly smaller files
          fps: 30, // 30fps preserves motion smoothness (24fps would make 60fps footage choppy)
          removeAudio: false,
          audioBitrate: 192, // Keep audio at good quality
          audioChannels: AudioChannels.stereo,
          maxFileSizeMB: null, // No size limit for archive
        );
      
      case ProcessingPreset.mobileAssets:
        // Mobile Assets / WebP preset
        // Optimized for both video and images for mobile app assets
        // Video: 720p for full-screen use (good balance for mobile devices)
        // Image: WebP format for optimal mobile performance
        return currentConfig.copyWith(
          // Video settings
          videoCodec: VideoCodec.h264,
          videoFormat: VideoFormat.mp4,
          activePreset: preset,
          height: 720, // 720p for full-screen mobile use (can be adjusted to 1080p if needed)
          crf: 28.0,
          fps: 30,
          removeAudio: false,
          audioBitrate: 128,
          audioChannels: AudioChannels.stereo,
          maxFileSizeMB: null, // No size limit for mobile assets
          // Image settings
          imageFormat: ImageFormat.webp,
          imageQuality: 75,
          imageMaxWidth: 1080,
        );
      
      case ProcessingPreset.icon:
        // Icon preset
        return currentConfig.copyWith(
          imageFormat: ImageFormat.webp,
          activePreset: preset,
          imageMaxWidth: 512,
          imageQuality: 90,
        );
    }
  }

  /// Parses a command string and returns an updated ProcessingConfig.
  /// 
  /// Command keywords (case-insensitive):
  /// - "mobile", "assets", "webp": Sets WebP format, quality 75, max width 1080
  /// - "icon": Sets WebP format, quality 90, max width 512
  /// 
  /// The parsed config is merged with the current config (not replaced entirely).
  /// 
  /// @deprecated Use applyPreset instead
  static ProcessingConfig parse(String command, ProcessingConfig currentConfig) {
    final lowerCommand = command.toLowerCase().trim();
    
    // Mobile Assets / WebP preset
    if (lowerCommand.contains('mobile') || 
        lowerCommand.contains('assets') || 
        lowerCommand.contains('webp')) {
      return applyPreset(ProcessingPreset.mobileAssets, currentConfig);
    }
    
    // Icon preset
    if (lowerCommand.contains('icon')) {
      return applyPreset(ProcessingPreset.icon, currentConfig);
    }
    
    // WhatsApp preset
    if (lowerCommand.contains('whatsapp') || lowerCommand.contains('discord')) {
      return applyPreset(ProcessingPreset.whatsapp, currentConfig);
    }
    
    // Social Media preset
    if (lowerCommand.contains('social') || 
        lowerCommand.contains('instagram') || 
        lowerCommand.contains('tiktok')) {
      return applyPreset(ProcessingPreset.socialMedia, currentConfig);
    }
    
    // Web Background preset
    if (lowerCommand.contains('web') || lowerCommand.contains('background')) {
      return applyPreset(ProcessingPreset.webBackground, currentConfig);
    }
    
    // GIF preset
    if (lowerCommand.contains('gif')) {
      return applyPreset(ProcessingPreset.gifAnimation, currentConfig);
    }
    
    // Audio Only preset
    if (lowerCommand.contains('audio') || lowerCommand.contains('mp3')) {
      return applyPreset(ProcessingPreset.audioOnly, currentConfig);
    }
    
    // Archive preset
    if (lowerCommand.contains('archive')) {
      return applyPreset(ProcessingPreset.archive, currentConfig);
    }
    
    // No matching preset, return current config unchanged
    return currentConfig;
  }
}
