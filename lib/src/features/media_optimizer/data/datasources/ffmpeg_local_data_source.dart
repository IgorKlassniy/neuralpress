import 'dart:io';
import 'package:path/path.dart' as p;
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/processing_config.dart';

/// Data source for FFmpeg operations using Process.run.
/// Handles binary path resolution and video/image compression.
class FFmpegLocalDataSource {
  /// Resolves the path to the FFmpeg binary.
  ///
  /// Priority:
  /// 1. Check in ffmpeg/bin/ folder relative to executable (Release mode)
  /// 2. Check in ffmpeg/bin/ folder relative to current directory (Debug mode)
  /// 3. Check alongside executable
  /// 4. Fallback to system command "ffmpeg" (system PATH)
  Future<String> _getBinaryPath() async {
    final String binaryName = Platform.isWindows ? 'ffmpeg.exe' : 'ffmpeg';
    
    // Get executable directory (works in both debug and release)
    final exeDir = p.dirname(Platform.resolvedExecutable);
    final currentDir = Directory.current.path;
    
    // Build list of possible paths to check
    // Priority order: release paths first, then debug paths
    final possiblePaths = <String>[
      // Release build paths (relative to executable)
      p.join(exeDir, 'ffmpeg', 'bin', binaryName),
      p.join(exeDir, '..', 'ffmpeg', 'bin', binaryName),
      p.join(exeDir, '..', '..', 'ffmpeg', 'bin', binaryName),
      // Debug build paths (relative to current directory)
      p.join(currentDir, 'ffmpeg', 'bin', binaryName),
      // Directly alongside executable
      p.join(exeDir, binaryName),
    ];
    
    print('Searching for FFmpeg...');
    print('Current directory: $currentDir');
    print('Executable directory: $exeDir');
    print('Executable path: ${Platform.resolvedExecutable}');
    
    // Check each path
    for (final path in possiblePaths) {
      final normalizedPath = p.normalize(path);
      final absolutePath = p.isAbsolute(normalizedPath) 
          ? normalizedPath 
          : p.absolute(normalizedPath);
      
      print('Checking: $absolutePath');
      final file = File(absolutePath);
      if (await file.exists()) {
        print('FFmpeg found at: $absolutePath');
        return absolutePath;
      }
    }

    // Last resort: try system PATH (will use runInShell: true)
    print('FFmpeg not found in local paths, falling back to system PATH');
    return binaryName;
  }
  
  /// Determines if we should use runInShell based on the binary path.
  /// Returns true only if the path is just a binary name (needs PATH lookup).
  /// For absolute paths, we use runInShell: false.
  bool _shouldUseShell(String binaryPath) {
    final binaryName = Platform.isWindows ? 'ffmpeg.exe' : 'ffmpeg';
    // Only use shell if it's just the binary name (system PATH lookup)
    // For absolute paths, use runInShell: false
    return binaryPath == binaryName;
  }

  /// Compresses a video file using FFmpeg with H.265 codec.
  ///
  /// [inputPath] - Path to the input video file.
  /// [outputPath] - Path where the compressed video will be saved.
  /// [config] - Processing configuration (CRF, height, FPS, etc.).
  ///
  /// Throws [FFmpegException] if compression fails.
  Future<void> compressVideo(
    String inputPath,
    String outputPath,
    ProcessingConfig config,
  ) async {
    // Use atomic write: output to .tmp file first
    final tempOutputPath = '$outputPath.tmp';

    // Build FFmpeg arguments per Master Design Document
    // Use min() to prevent upscaling: scale=-2:'min(480,ih)' means
    // "Take the minimum between target height (480) and input height (ih)"
    // If video is 1080p -> becomes 480p. If video is 240p -> stays 240p.
    final scaleFilter = "scale=-2:'min(${config.height},ih)',fps=${config.fps}";
    final videoFormat = config.videoFormat ?? VideoFormat.mp4;
    final formatString = _getVideoFormatString(videoFormat);
    
    final arguments = <String>[
      '-i', inputPath, // Input file
      '-c:v', config.videoCodec == VideoCodec.h264 ? 'libx264' : 'libx265', // Codec selection
      if (config.videoCodec == VideoCodec.h265) ...['-tag:v', 'hvc1'], // Apple compatibility tag (H.265 only)
      '-crf', config.crf.toStringAsFixed(0), // Quality (0-51)
      '-preset', config.videoPreset, // Encoding speed vs compression
      '-vf', scaleFilter, // Scale and FPS (no upscaling)
      if (config.removeAudio) '-an', // Remove audio if configured
      if (!config.removeAudio && config.audioBitrate != null) ...[
        '-c:a', 'aac', // Audio codec
        '-b:a', '${config.audioBitrate}k', // Audio bitrate
        if (config.audioChannels != null)
          '-ac', config.audioChannels == AudioChannels.mono ? '1' : '2', // Audio channels
      ],
      '-f', formatString, // Explicitly specify output format (required for .tmp extension)
      '-y', // Overwrite output file
      tempOutputPath, // Output to temp file
    ];

    try {
      final ffmpegPath = await _getBinaryPath();
      final useShell = _shouldUseShell(ffmpegPath);
      
      // Log the command for debugging
      print('FFmpeg command: $ffmpegPath ${arguments.join(' ')}');
      
      final result = await Process.run(
        ffmpegPath,
        arguments,
        runInShell: useShell,
      );

      if (result.exitCode != 0) {
        final stderrOutput = result.stderr.toString();
        final stdoutOutput = result.stdout.toString();
        print('FFmpeg stderr: $stderrOutput');
        print('FFmpeg stdout: $stdoutOutput');
        
        throw FFmpegException(
          message: 'FFmpeg failed with exit code ${result.exitCode}',
          stderr: stderrOutput.isNotEmpty ? stderrOutput : stdoutOutput,
        );
      }

      // Atomic rename: only rename if compression succeeded
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.rename(outputPath);
      } else {
        throw FFmpegException(
          message: 'Output file was not created',
          stderr: 'Expected output at: $tempOutputPath',
        );
      }
    } on FFmpegException {
      rethrow;
    } on ProcessException catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'FFmpeg executable not found. Please ensure FFmpeg is installed and accessible.\n'
            'Error: ${e.message}',
        stderr: e.toString(),
      );
    } catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'Failed to compress video: ${e.toString()}',
        stderr: e.toString(),
      );
    }
  }

  /// Compresses a video file with a target file size limit (two-pass encoding).
  ///
  /// [inputPath] - Path to the input video file.
  /// [outputPath] - Path where the compressed video will be saved.
  /// [config] - Processing configuration with maxFileSizeMB set.
  ///
  /// Throws [FFmpegException] if compression fails.
  Future<void> compressVideoWithSizeLimit(
    String inputPath,
    String outputPath,
    ProcessingConfig config,
  ) async {
    if (config.maxFileSizeMB == null) {
      throw FFmpegException(
        message: 'maxFileSizeMB must be set for size-limited compression',
        stderr: '',
      );
    }

    // Use atomic write: output to .tmp file first
    final tempOutputPath = '$outputPath.tmp';
    final passLogFile = '$outputPath.ffmpeg2pass.log';

    try {
      final ffmpegPath = await _getBinaryPath();
      final useShell = _shouldUseShell(ffmpegPath);

      // Step 1: Get video duration
      final probeResult = await Process.run(
        ffmpegPath,
        ['-i', inputPath],
        runInShell: useShell,
      );

      // Parse duration from stderr (FFmpeg outputs info to stderr)
      final stderrOutput = probeResult.stderr.toString();
      final durationMatch = RegExp(r'Duration: (\d{2}):(\d{2}):(\d{2})\.(\d{2})')
          .firstMatch(stderrOutput);
      
      if (durationMatch == null) {
        throw FFmpegException(
          message: 'Could not determine video duration',
          stderr: stderrOutput,
        );
      }

      final hours = int.parse(durationMatch.group(1)!);
      final minutes = int.parse(durationMatch.group(2)!);
      final seconds = int.parse(durationMatch.group(3)!);
      final centiseconds = int.parse(durationMatch.group(4)!);
      final durationSeconds = hours * 3600 + minutes * 60 + seconds + centiseconds / 100.0;

      // Step 2: Calculate target bitrate
      // Reserve some space for audio (typically 10-20% of total)
      final audioBitrateKbps = config.audioBitrate ?? 128;
      final audioSizeMB = (audioBitrateKbps * durationSeconds) / (8 * 1024);
      final availableSizeMB = config.maxFileSizeMB! - audioSizeMB;
      final targetBitrateKbps = ((availableSizeMB * 8 * 1024) / durationSeconds).round();

      // Ensure minimum bitrate (at least 100kbps)
      final finalBitrateKbps = targetBitrateKbps < 100 ? 100 : targetBitrateKbps;

      // Step 3: Two-pass encoding
      final scaleFilter = "scale=-2:'min(${config.height},ih)',fps=${config.fps}";
      
      // Pass 1: Analysis pass
      final pass1Args = <String>[
        '-i', inputPath,
        '-c:v', config.videoCodec == VideoCodec.h264 ? 'libx264' : 'libx265',
        '-b:v', '${finalBitrateKbps}k',
        '-maxrate', '${finalBitrateKbps}k',
        '-bufsize', '${finalBitrateKbps * 2}k',
        '-vf', scaleFilter,
        '-pass', '1',
        '-passlogfile', passLogFile,
        '-f', 'null',
        '-y',
        if (Platform.isWindows) 'NUL' else '/dev/null',
      ];

      print('FFmpeg pass 1: $ffmpegPath ${pass1Args.join(' ')}');
      final pass1Result = await Process.run(ffmpegPath, pass1Args, runInShell: useShell);

      if (pass1Result.exitCode != 0) {
        final stderrOutput = pass1Result.stderr.toString();
        print('FFmpeg pass 1 stderr: $stderrOutput');
        throw FFmpegException(
          message: 'FFmpeg pass 1 failed with exit code ${pass1Result.exitCode}',
          stderr: stderrOutput,
        );
      }

      // Pass 2: Encoding pass
      final pass2Args = <String>[
        '-i', inputPath,
        '-c:v', config.videoCodec == VideoCodec.h264 ? 'libx264' : 'libx265',
        if (config.videoCodec == VideoCodec.h265) ...['-tag:v', 'hvc1'],
        '-b:v', '${finalBitrateKbps}k',
        '-maxrate', '${finalBitrateKbps}k',
        '-bufsize', '${finalBitrateKbps * 2}k',
        '-preset', config.videoPreset,
        '-vf', scaleFilter,
        '-pass', '2',
        '-passlogfile', passLogFile,
        if (config.removeAudio) '-an',
        if (!config.removeAudio && config.audioBitrate != null) ...[
          '-c:a', 'aac',
          '-b:a', '${config.audioBitrate}k',
          if (config.audioChannels != null)
            '-ac', config.audioChannels == AudioChannels.mono ? '1' : '2',
        ],
        '-f', 'mp4',
        '-y',
        tempOutputPath,
      ];

      print('FFmpeg pass 2: $ffmpegPath ${pass2Args.join(' ')}');
      final pass2Result = await Process.run(ffmpegPath, pass2Args, runInShell: useShell);

      if (pass2Result.exitCode != 0) {
        final stderrOutput = pass2Result.stderr.toString();
        print('FFmpeg pass 2 stderr: $stderrOutput');
        throw FFmpegException(
          message: 'FFmpeg pass 2 failed with exit code ${pass2Result.exitCode}',
          stderr: stderrOutput,
        );
      }

      // Cleanup pass log files
      try {
        final passLogPattern = RegExp(r'\.ffmpeg2pass\.log');
        final dir = p.dirname(passLogFile);
        final dirList = await Directory(dir).list().toList();
        for (final entity in dirList) {
          if (entity is File && passLogPattern.hasMatch(entity.path)) {
            await entity.delete();
          }
        }
      } catch (e) {
        // Ignore cleanup errors
        print('Warning: Could not cleanup pass log files: $e');
      }

      // Atomic rename: only rename if compression succeeded
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.rename(outputPath);
      } else {
        throw FFmpegException(
          message: 'Output file was not created',
          stderr: 'Expected output at: $tempOutputPath',
        );
      }
    } on FFmpegException {
      rethrow;
    } on ProcessException catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'FFmpeg executable not found. Please ensure FFmpeg is installed and accessible.\n'
            'Error: ${e.message}',
        stderr: e.toString(),
      );
    } catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'Failed to compress video with size limit: ${e.toString()}',
        stderr: e.toString(),
      );
    }
  }

  /// Converts a video file to GIF format using two-pass encoding with palettegen.
  ///
  /// [inputPath] - Path to the input video file.
  /// [outputPath] - Path where the GIF will be saved.
  /// [config] - Processing configuration (height, fps).
  ///
  /// Throws [FFmpegException] if conversion fails.
  Future<void> convertToGif(
    String inputPath,
    String outputPath,
    ProcessingConfig config,
  ) async {
    // Use atomic write: output to .tmp file first
    final tempOutputPath = '$outputPath.tmp';
    final palettePath = '$outputPath.palette.png';

    try {
      final ffmpegPath = await _getBinaryPath();
      final useShell = _shouldUseShell(ffmpegPath);

      // Pass 1: Generate color palette
      final paletteArgs = <String>[
        '-i', inputPath,
        '-vf', "fps=${config.fps},scale=${config.height}:-1:flags=lanczos,palettegen",
        '-y',
        palettePath,
      ];

      print('FFmpeg palettegen: $ffmpegPath ${paletteArgs.join(' ')}');
      final paletteResult = await Process.run(
        ffmpegPath,
        paletteArgs,
        runInShell: useShell,
      );

      if (paletteResult.exitCode != 0) {
        final stderrOutput = paletteResult.stderr.toString();
        print('FFmpeg palettegen stderr: $stderrOutput');
        throw FFmpegException(
          message: 'FFmpeg palettegen failed with exit code ${paletteResult.exitCode}',
          stderr: stderrOutput,
        );
      }

      // Pass 2: Convert using palette
      final gifArgs = <String>[
        '-i', inputPath,
        '-i', palettePath,
        '-filter_complex', "fps=${config.fps},scale=${config.height}:-1:flags=lanczos[x];[x][1:v]paletteuse",
        '-y',
        tempOutputPath,
      ];

      print('FFmpeg GIF conversion: $ffmpegPath ${gifArgs.join(' ')}');
      final gifResult = await Process.run(
        ffmpegPath,
        gifArgs,
        runInShell: useShell,
      );

      if (gifResult.exitCode != 0) {
        final stderrOutput = gifResult.stderr.toString();
        print('FFmpeg GIF conversion stderr: $stderrOutput');
        throw FFmpegException(
          message: 'FFmpeg GIF conversion failed with exit code ${gifResult.exitCode}',
          stderr: stderrOutput,
        );
      }

      // Cleanup palette file
      try {
        final paletteFile = File(palettePath);
        if (await paletteFile.exists()) {
          await paletteFile.delete();
        }
      } catch (e) {
        // Ignore cleanup errors
        print('Warning: Could not cleanup palette file: $e');
      }

      // Atomic rename: only rename if conversion succeeded
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.rename(outputPath);
      } else {
        throw FFmpegException(
          message: 'Output file was not created',
          stderr: 'Expected output at: $tempOutputPath',
        );
      }
    } on FFmpegException {
      rethrow;
    } on ProcessException catch (e) {
      // Clean up temp files on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      final paletteFile = File(palettePath);
      if (await paletteFile.exists()) {
        await paletteFile.delete();
      }
      throw FFmpegException(
        message: 'FFmpeg executable not found. Please ensure FFmpeg is installed and accessible.\n'
            'Error: ${e.message}',
        stderr: e.toString(),
      );
    } catch (e) {
      // Clean up temp files on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      final paletteFile = File(palettePath);
      if (await paletteFile.exists()) {
        await paletteFile.delete();
      }
      throw FFmpegException(
        message: 'Failed to convert to GIF: ${e.toString()}',
        stderr: e.toString(),
      );
    }
  }

  /// Extracts audio from a video file and converts it to MP3.
  ///
  /// [inputPath] - Path to the input video file.
  /// [outputPath] - Path where the MP3 will be saved.
  /// [config] - Processing configuration (audioBitrate, audioChannels).
  ///
  /// Throws [FFmpegException] if extraction fails.
  Future<void> extractAudio(
    String inputPath,
    String outputPath,
    ProcessingConfig config,
  ) async {
    // Use atomic write: output to .tmp file first
    final tempOutputPath = '$outputPath.tmp';

    final arguments = <String>[
      '-i', inputPath,
      '-vn', // No video
      '-c:a', 'libmp3lame',
      if (config.audioBitrate != null) '-b:a', '${config.audioBitrate}k',
      if (config.audioChannels != null)
        '-ac', config.audioChannels == AudioChannels.mono ? '1' : '2',
      '-y',
      tempOutputPath,
    ];

    try {
      final ffmpegPath = await _getBinaryPath();
      final useShell = _shouldUseShell(ffmpegPath);

      // Log the command for debugging
      print('FFmpeg extract audio: $ffmpegPath ${arguments.join(' ')}');

      final result = await Process.run(
        ffmpegPath,
        arguments,
        runInShell: useShell,
      );

      if (result.exitCode != 0) {
        final stderrOutput = result.stderr.toString();
        final stdoutOutput = result.stdout.toString();
        print('FFmpeg stderr: $stderrOutput');
        print('FFmpeg stdout: $stdoutOutput');

        throw FFmpegException(
          message: 'FFmpeg failed with exit code ${result.exitCode}',
          stderr: stderrOutput.isNotEmpty ? stderrOutput : stdoutOutput,
        );
      }

      // Atomic rename: only rename if extraction succeeded
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.rename(outputPath);
      } else {
        throw FFmpegException(
          message: 'Output file was not created',
          stderr: 'Expected output at: $tempOutputPath',
        );
      }
    } on FFmpegException {
      rethrow;
    } on ProcessException catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'FFmpeg executable not found. Please ensure FFmpeg is installed and accessible.\n'
            'Error: ${e.message}',
        stderr: e.toString(),
      );
    } catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'Failed to extract audio: ${e.toString()}',
        stderr: e.toString(),
      );
    }
  }

  /// Compresses/converts an image file to WebP format.
  ///
  /// [inputPath] - Path to the input image file.
  /// [outputPath] - Path where the compressed image will be saved.
  /// [config] - Processing configuration (maxImageWidth).
  ///
  /// Throws [FFmpegException] if compression fails.
  Future<void> compressImage(
    String inputPath,
    String outputPath,
    ProcessingConfig config,
  ) async {
    // Use atomic write: output to .tmp file first
    final tempOutputPath = '$outputPath.tmp';

    // Build FFmpeg arguments for image conversion
    // Scale down only if larger than max width (no upscaling)
    // FFmpeg scale filter: use min() function to prevent upscaling
    // Syntax: scale='min(iw,MAX_WIDTH)':-1 (quotes needed for expressions with functions)
    final scaleFilter = "scale='min(iw,${config.imageMaxWidth})':-1";
    final imageFormat = config.imageFormat ?? ImageFormat.webp;
    final formatString = _getImageFormatString(imageFormat);
    final codec = _getImageCodec(imageFormat);
    final qualityArgs = _getImageQualityArgs(imageFormat, config.imageQuality);
    
    final arguments = <String>[
      '-i', inputPath, // Input file
      '-vf', scaleFilter, // Scale down only, maintain aspect ratio
      ...codec, // Codec arguments
      ...qualityArgs, // Quality arguments
      '-f', formatString, // Explicitly specify output format (required for .tmp extension)
      '-y', // Overwrite output file
      tempOutputPath, // Output to temp file
    ];

    try {
      final ffmpegPath = await _getBinaryPath();
      final useShell = _shouldUseShell(ffmpegPath);
      
      // Log the command for debugging
      print('FFmpeg command: $ffmpegPath ${arguments.join(' ')}');
      
      final result = await Process.run(
        ffmpegPath,
        arguments,
        runInShell: useShell,
      );

      if (result.exitCode != 0) {
        final stderrOutput = result.stderr.toString();
        final stdoutOutput = result.stdout.toString();
        print('FFmpeg stderr: $stderrOutput');
        print('FFmpeg stdout: $stdoutOutput');
        
        throw FFmpegException(
          message: 'FFmpeg failed with exit code ${result.exitCode}',
          stderr: stderrOutput.isNotEmpty ? stderrOutput : stdoutOutput,
        );
      }

      // Atomic rename: only rename if compression succeeded
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.rename(outputPath);
      } else {
        throw FFmpegException(
          message: 'Output file was not created',
          stderr: 'Expected output at: $tempOutputPath',
        );
      }
    } on FFmpegException {
      rethrow;
    } on ProcessException catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'FFmpeg executable not found. Please ensure FFmpeg is installed and accessible.\n'
            'Error: ${e.message}',
        stderr: e.toString(),
      );
    } catch (e) {
      // Clean up temp file on error
      final tempFile = File(tempOutputPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      throw FFmpegException(
        message: 'Failed to compress image: ${e.toString()}',
        stderr: e.toString(),
      );
    }
  }

  /// Gets the FFmpeg format string for a video format.
  String _getVideoFormatString(VideoFormat format) {
    switch (format) {
      case VideoFormat.mp4:
        return 'mp4';
      case VideoFormat.mov:
        return 'mov';
      case VideoFormat.avi:
        return 'avi';
      case VideoFormat.mkv:
        return 'matroska';
      case VideoFormat.gif:
        return 'gif';
      case VideoFormat.mp3:
        return 'mp3';
    }
  }

  /// Gets the FFmpeg format string for an image format.
  String _getImageFormatString(ImageFormat format) {
    switch (format) {
      case ImageFormat.jpg:
        return 'image2';
      case ImageFormat.png:
        return 'image2';
      case ImageFormat.webp:
        return 'webp';
    }
  }

  /// Gets the codec arguments for an image format.
  List<String> _getImageCodec(ImageFormat format) {
    switch (format) {
      case ImageFormat.jpg:
        return ['-c:v', 'mjpeg'];
      case ImageFormat.png:
        return ['-c:v', 'png'];
      case ImageFormat.webp:
        return ['-c:v', 'libwebp'];
    }
  }

  /// Gets the quality arguments for an image format.
  /// JPG: -q:v 2-31 (map from 0-100: 100->2, 0->31)
  /// PNG: -compression_level 0-9 (map from 0-100: 100->0, 0->9)
  /// WebP: -quality 0-100 (direct mapping)
  List<String> _getImageQualityArgs(ImageFormat format, int quality) {
    switch (format) {
      case ImageFormat.jpg:
        // Map 0-100 to 31-2 (inverse: higher quality = lower q:v)
        final qv = 31 - ((quality / 100) * 29).round().clamp(2, 31);
        return ['-q:v', qv.toString()];
      case ImageFormat.png:
        // Map 0-100 to 9-0 (inverse: higher quality = lower compression)
        final compressionLevel = 9 - ((quality / 100) * 9).round().clamp(0, 9);
        return ['-compression_level', compressionLevel.toString()];
      case ImageFormat.webp:
        return ['-quality', quality.toString()];
    }
  }
}
