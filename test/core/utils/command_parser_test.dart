import 'package:flutter_test/flutter_test.dart';
import 'package:neuralpress/src/core/utils/command_parser.dart';
import 'package:neuralpress/src/features/media_optimizer/domain/entities/processing_config.dart';

void main() {
  // Base config for testing - using default values
  ProcessingConfig getBaseConfig() {
    return const ProcessingConfig();
  }

  group('Preset Parsing', () {
    test(
      'Given command \'whatsapp\', When parsed, Then return Config with VideoFormat.mp4 and CRF 30.0',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('whatsapp', baseConfig);

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 30.0);
        expect(result.height, 720);
        expect(result.fps, 24);
        expect(result.activePreset, ProcessingPreset.whatsapp);
        expect(result.videoCodec, VideoCodec.h264);
        expect(result.audioBitrate, 128);
        expect(result.audioChannels, AudioChannels.mono);
        expect(result.maxFileSizeMB, 15);
        expect(result.removeAudio, false);
        expect(result.imageFormat, ImageFormat.webp);
        expect(result.imageMaxWidth, 1080);
        expect(result.imageQuality, 75);
      },
    );

    test(
      'Given command \'WhatsApp\' (mixed case), When parsed, Then return WhatsApp preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('WhatsApp', baseConfig);

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 30.0);
        expect(result.activePreset, ProcessingPreset.whatsapp);
      },
    );

    test(
      'Given command \'DISCORD\' (uppercase), When parsed, Then return WhatsApp preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('DISCORD', baseConfig);

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 30.0);
        expect(result.activePreset, ProcessingPreset.whatsapp);
      },
    );

    test(
      'Given empty string command, When parsed, Then return unchanged config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('', baseConfig);

        expect(result, equals(baseConfig));
        expect(result.crf, baseConfig.crf);
        expect(result.height, baseConfig.height);
        expect(result.activePreset, baseConfig.activePreset);
      },
    );

    test(
      'Given unknown command, When parsed, Then return unchanged config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('unknown_command', baseConfig);

        expect(result, equals(baseConfig));
        expect(result.crf, baseConfig.crf);
        expect(result.height, baseConfig.height);
        expect(result.activePreset, baseConfig.activePreset);
      },
    );

    test(
      'Given command with whitespace, When parsed, Then trim and parse correctly',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('  whatsapp  ', baseConfig);

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 30.0);
        expect(result.activePreset, ProcessingPreset.whatsapp);
      },
    );

    test(
      'Given command \'social\', When parsed, Then return Social Media preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('social', baseConfig);

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 23.0);
        expect(result.height, 1080);
        expect(result.fps, 30);
        expect(result.activePreset, ProcessingPreset.socialMedia);
        expect(result.audioBitrate, 192);
        expect(result.audioChannels, AudioChannels.stereo);
      },
    );

    test(
      'Given command \'mobile\', When parsed, Then return Mobile Assets preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('mobile', baseConfig);

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 28.0);
        expect(result.height, 720);
        expect(result.activePreset, ProcessingPreset.mobileAssets);
        expect(result.imageFormat, ImageFormat.webp);
      },
    );

    test(
      'Given command \'icon\', When parsed, Then return Icon preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('icon', baseConfig);

        expect(result.activePreset, ProcessingPreset.icon);
        expect(result.imageFormat, ImageFormat.webp);
        expect(result.imageMaxWidth, 512);
        expect(result.imageQuality, 90);
      },
    );

    test(
      'Given command \'gif\', When parsed, Then return GIF Animation preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('gif', baseConfig);

        expect(result.videoFormat, VideoFormat.gif);
        expect(result.height, 480);
        expect(result.fps, 15);
        expect(result.activePreset, ProcessingPreset.gifAnimation);
        expect(result.removeAudio, true);
      },
    );

    test(
      'Given command \'audio\', When parsed, Then return Audio Only preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('audio', baseConfig);

        expect(result.videoFormat, VideoFormat.mp3);
        expect(result.activePreset, ProcessingPreset.audioOnly);
        expect(result.removeAudio, false);
        expect(result.audioBitrate, 192);
        expect(result.audioChannels, AudioChannels.stereo);
      },
    );

    test(
      'Given command \'archive\', When parsed, Then return Archive preset config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('archive', baseConfig);

        expect(result.videoCodec, VideoCodec.h265);
        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 28.0);
        expect(result.height, 1080);
        expect(result.fps, 30);
        expect(result.activePreset, ProcessingPreset.archive);
      },
    );
  });

  group('Preset Application', () {
    test(
      'Given WhatsApp preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.whatsapp,
          baseConfig,
        );

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 30.0);
        expect(result.height, 720);
        expect(result.fps, 24);
        expect(result.activePreset, ProcessingPreset.whatsapp);
        expect(result.videoCodec, VideoCodec.h264);
        expect(result.audioBitrate, 128);
        expect(result.audioChannels, AudioChannels.mono);
        expect(result.maxFileSizeMB, 15);
        expect(result.removeAudio, false);
        expect(result.imageFormat, ImageFormat.webp);
        expect(result.imageMaxWidth, 1080);
        expect(result.imageQuality, 75);
      },
    );

    test(
      'Given None preset, When applied, Then return unchanged config',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.none,
          baseConfig,
        );

        expect(result, equals(baseConfig));
        expect(result.crf, baseConfig.crf);
        expect(result.height, baseConfig.height);
        expect(result.activePreset, baseConfig.activePreset);
      },
    );

    test(
      'Given all available presets, When applied, Then return configs with correct activePreset',
      () {
        final baseConfig = getBaseConfig();

        for (final preset in CommandParser.availablePresets) {
          final result = CommandParser.applyPreset(preset, baseConfig);
          // None preset returns unchanged config, so activePreset remains null
          if (preset == ProcessingPreset.none) {
            expect(result.activePreset, isNull, reason: 'None preset should not change activePreset');
          } else {
            expect(result.activePreset, preset, reason: 'Preset $preset should set activePreset correctly');
          }
        }
      },
    );

    test(
      'Given Social Media preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.socialMedia,
          baseConfig,
        );

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 23.0);
        expect(result.height, 1080);
        expect(result.fps, 30);
        expect(result.activePreset, ProcessingPreset.socialMedia);
        expect(result.audioBitrate, 192);
        expect(result.audioChannels, AudioChannels.stereo);
        expect(result.maxFileSizeMB, null);
      },
    );

    test(
      'Given Web Background preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.webBackground,
          baseConfig,
        );

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 33.0);
        expect(result.height, 720);
        expect(result.fps, 24);
        expect(result.activePreset, ProcessingPreset.webBackground);
        expect(result.removeAudio, true);
        expect(result.audioBitrate, null);
        expect(result.audioChannels, null);
      },
    );

    test(
      'Given GIF Animation preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.gifAnimation,
          baseConfig,
        );

        expect(result.videoFormat, VideoFormat.gif);
        expect(result.height, 480);
        expect(result.fps, 15);
        expect(result.activePreset, ProcessingPreset.gifAnimation);
        expect(result.removeAudio, true);
      },
    );

    test(
      'Given Audio Only preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.audioOnly,
          baseConfig,
        );

        expect(result.videoFormat, VideoFormat.mp3);
        expect(result.activePreset, ProcessingPreset.audioOnly);
        expect(result.removeAudio, false); // Critical: must be false for audio extraction
        expect(result.audioBitrate, 192);
        expect(result.audioChannels, AudioChannels.stereo);
      },
    );

    test(
      'Given Archive preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.archive,
          baseConfig,
        );

        expect(result.videoCodec, VideoCodec.h265);
        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 28.0);
        expect(result.height, 1080);
        expect(result.fps, 30);
        expect(result.activePreset, ProcessingPreset.archive);
        expect(result.removeAudio, false);
        expect(result.audioBitrate, 192);
      },
    );

    test(
      'Given Mobile Assets preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.mobileAssets,
          baseConfig,
        );

        expect(result.videoFormat, VideoFormat.mp4);
        expect(result.crf, 28.0);
        expect(result.height, 720);
        expect(result.fps, 30);
        expect(result.activePreset, ProcessingPreset.mobileAssets);
        expect(result.imageFormat, ImageFormat.webp);
        expect(result.imageQuality, 75);
        expect(result.imageMaxWidth, 1080);
      },
    );

    test(
      'Given Icon preset, When applied, Then return config with correct settings',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.applyPreset(
          ProcessingPreset.icon,
          baseConfig,
        );

        expect(result.activePreset, ProcessingPreset.icon);
        expect(result.imageFormat, ImageFormat.webp);
        expect(result.imageMaxWidth, 512);
        expect(result.imageQuality, 90);
      },
    );
  });

  group('Edge Cases', () {
    test(
      'Given base config with custom values, When preset applied, Then override only preset-specific fields',
      () {
        final customConfig = getBaseConfig().copyWith(
          crf: 20.0,
          height: 1080,
          outputDir: '/custom/path',
        );
        final result = CommandParser.applyPreset(
          ProcessingPreset.whatsapp,
          customConfig,
        );

        // Preset should override these
        expect(result.crf, 30.0);
        expect(result.height, 720);
        expect(result.activePreset, ProcessingPreset.whatsapp);

        // Non-preset fields should be preserved
        expect(result.outputDir, '/custom/path');
      },
    );

    test(
      'Given parse() with multiple keywords, When parsed, Then match first keyword found',
      () {
        final baseConfig = getBaseConfig();
        // 'mobile' comes before 'whatsapp' in the parse() logic
        final result = CommandParser.parse('mobile whatsapp', baseConfig);

        expect(result.activePreset, ProcessingPreset.mobileAssets);
      },
    );

    test(
      'Given parse() with partial keyword match, When parsed, Then match correctly',
      () {
        final baseConfig = getBaseConfig();
        final result = CommandParser.parse('whatsapp_message', baseConfig);

        expect(result.activePreset, ProcessingPreset.whatsapp);
      },
    );
  });

  group('Preset Name Getter', () {
    test(
      'Given all presets, When getPresetName called, Then return correct display names',
      () {
        expect(
          CommandParser.getPresetName(ProcessingPreset.none),
          'None',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.whatsapp),
          'WhatsApp / Discord',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.socialMedia),
          'Social Media (Instagram/TikTok)',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.webBackground),
          'Web Background',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.gifAnimation),
          'GIF Animation',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.audioOnly),
          'Audio Only (MP3)',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.archive),
          'Archive (H.265)',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.mobileAssets),
          'Mobile Assets',
        );
        expect(
          CommandParser.getPresetName(ProcessingPreset.icon),
          'Icon',
        );
      },
    );
  });
}
