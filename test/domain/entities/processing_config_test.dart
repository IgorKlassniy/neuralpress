import 'package:flutter_test/flutter_test.dart';
import 'package:neuralpress/src/core/utils/command_parser.dart';
import 'package:neuralpress/src/features/media_optimizer/domain/entities/processing_config.dart';

void main() {
  group('ProcessingConfig', () {
    test(
      'Given default constructor, When created, Then returns config with default values',
      () {
        const config = ProcessingConfig();

        expect(config.crf, 28.0);
        expect(config.height, 480);
        expect(config.fps, 24);
        expect(config.removeAudio, true);
        expect(config.videoPreset, 'medium');
        expect(config.imageMaxWidth, 1080);
        expect(config.imageQuality, 75);
        expect(config.videoCodec, VideoCodec.h265);
        expect(config.videoFormat, isNull);
        expect(config.imageFormat, isNull);
        expect(config.activePreset, isNull);
        expect(config.audioBitrate, isNull);
        expect(config.audioChannels, isNull);
        expect(config.maxFileSizeMB, isNull);
        expect(config.outputDir, isNull);
      },
    );

    test(
      'Given custom constructor values, When created, Then returns config with specified values',
      () {
        const config = ProcessingConfig(
          crf: 23.0,
          height: 1080,
          fps: 30,
          removeAudio: false,
          videoPreset: 'slow',
          imageMaxWidth: 1920,
          imageQuality: 90,
          videoCodec: VideoCodec.h264,
          videoFormat: VideoFormat.mp4,
          imageFormat: ImageFormat.webp,
          activePreset: ProcessingPreset.whatsapp,
          audioBitrate: 192,
          audioChannels: AudioChannels.stereo,
          maxFileSizeMB: 50,
          outputDir: '/path/to/output',
        );

        expect(config.crf, 23.0);
        expect(config.height, 1080);
        expect(config.fps, 30);
        expect(config.removeAudio, false);
        expect(config.videoPreset, 'slow');
        expect(config.imageMaxWidth, 1920);
        expect(config.imageQuality, 90);
        expect(config.videoCodec, VideoCodec.h264);
        expect(config.videoFormat, VideoFormat.mp4);
        expect(config.imageFormat, ImageFormat.webp);
        expect(config.activePreset, ProcessingPreset.whatsapp);
        expect(config.audioBitrate, 192);
        expect(config.audioChannels, AudioChannels.stereo);
        expect(config.maxFileSizeMB, 50);
        expect(config.outputDir, '/path/to/output');
      },
    );

    group('copyWith', () {
      test(
        'Given config with default values, When copyWith with all fields, Then returns new config with updated values',
        () {
          const baseConfig = ProcessingConfig();
          final updatedConfig = baseConfig.copyWith(
            crf: 23.0,
            height: 1080,
            fps: 30,
            removeAudio: false,
            videoPreset: 'slow',
            imageMaxWidth: 1920,
            imageQuality: 90,
            videoCodec: VideoCodec.h264,
            videoFormat: VideoFormat.mp4,
            imageFormat: ImageFormat.webp,
            activePreset: ProcessingPreset.whatsapp,
            audioBitrate: 192,
            audioChannels: AudioChannels.stereo,
            maxFileSizeMB: 50,
            outputDir: '/path/to/output',
          );

          expect(updatedConfig.crf, 23.0);
          expect(updatedConfig.height, 1080);
          expect(updatedConfig.fps, 30);
          expect(updatedConfig.removeAudio, false);
          expect(updatedConfig.videoPreset, 'slow');
          expect(updatedConfig.imageMaxWidth, 1920);
          expect(updatedConfig.imageQuality, 90);
          expect(updatedConfig.videoCodec, VideoCodec.h264);
          expect(updatedConfig.videoFormat, VideoFormat.mp4);
          expect(updatedConfig.imageFormat, ImageFormat.webp);
          expect(updatedConfig.activePreset, ProcessingPreset.whatsapp);
          expect(updatedConfig.audioBitrate, 192);
          expect(updatedConfig.audioChannels, AudioChannels.stereo);
          expect(updatedConfig.maxFileSizeMB, 50);
          expect(updatedConfig.outputDir, '/path/to/output');
        },
      );

      test(
        'Given config with values, When copyWith with null values, Then preserves original values',
        () {
          const baseConfig = ProcessingConfig(
            crf: 23.0,
            height: 1080,
            videoFormat: VideoFormat.mp4,
            audioBitrate: 192,
            outputDir: '/original/path',
          );

          final updatedConfig = baseConfig.copyWith(
            crf: null,
            height: null,
            videoFormat: null,
            audioBitrate: null,
            outputDir: null,
          );

          expect(updatedConfig.crf, 23.0);
          expect(updatedConfig.height, 1080);
          expect(updatedConfig.videoFormat, VideoFormat.mp4);
          expect(updatedConfig.audioBitrate, 192);
          expect(updatedConfig.outputDir, '/original/path');
        },
      );

      test(
        'Given config, When copyWith with partial fields, Then updates only specified fields',
        () {
          const baseConfig = ProcessingConfig(
            crf: 28.0,
            height: 480,
            fps: 24,
          );

          final updatedConfig = baseConfig.copyWith(
            crf: 23.0,
            fps: 30,
          );

          expect(updatedConfig.crf, 23.0);
          expect(updatedConfig.height, 480); // Preserved
          expect(updatedConfig.fps, 30);
        },
      );
    });

    group('outputFormat getter', () {
      test(
        'Given config with videoFormat set, When accessing outputFormat, Then returns videoFormat value',
        () {
          const config = ProcessingConfig(
            videoFormat: VideoFormat.mp4,
          );

          expect(config.outputFormat, VideoFormat.mp4);
        },
      );

      test(
        'Given config with videoFormat null, When accessing outputFormat, Then returns null',
        () {
          const config = ProcessingConfig();

          expect(config.outputFormat, isNull);
        },
      );

      test(
        'Given config with different videoFormat values, When accessing outputFormat, Then returns correct format',
        () {
          const formats = [
            VideoFormat.mp4,
            VideoFormat.mov,
            VideoFormat.avi,
            VideoFormat.mkv,
            VideoFormat.gif,
            VideoFormat.mp3,
          ];

          for (final format in formats) {
            final config = ProcessingConfig(videoFormat: format);
            expect(config.outputFormat, format);
          }
        },
      );
    });
  });
}
