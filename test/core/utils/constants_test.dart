import 'package:flutter_test/flutter_test.dart';
import 'package:neuralpress/src/core/utils/constants.dart';

void main() {
  group('Constants', () {
    group('supportedVideoExtensions', () {
      test(
        'Given supportedVideoExtensions, When accessed, Then contains expected video extensions',
        () {
          expect(supportedVideoExtensions, contains('.mp4'));
          expect(supportedVideoExtensions, contains('.mov'));
          expect(supportedVideoExtensions, contains('.avi'));
          expect(supportedVideoExtensions, contains('.mkv'));
        },
      );

      test(
        'Given supportedVideoExtensions, When accessed, Then does not contain image extensions',
        () {
          expect(supportedVideoExtensions, isNot(contains('.jpg')));
          expect(supportedVideoExtensions, isNot(contains('.png')));
          expect(supportedVideoExtensions, isNot(contains('.webp')));
        },
      );

      test(
        'Given supportedVideoExtensions, When accessed, Then list is not empty',
        () {
          expect(supportedVideoExtensions, isNotEmpty);
        },
      );
    });

    group('supportedImageExtensions', () {
      test(
        'Given supportedImageExtensions, When accessed, Then contains expected image extensions',
        () {
          expect(supportedImageExtensions, contains('.jpg'));
          expect(supportedImageExtensions, contains('.jpeg'));
          expect(supportedImageExtensions, contains('.png'));
          expect(supportedImageExtensions, contains('.heic'));
        },
      );

      test(
        'Given supportedImageExtensions, When accessed, Then does not contain video extensions',
        () {
          expect(supportedImageExtensions, isNot(contains('.mp4')));
          expect(supportedImageExtensions, isNot(contains('.mov')));
          expect(supportedImageExtensions, isNot(contains('.avi')));
        },
      );

      test(
        'Given supportedImageExtensions, When accessed, Then list is not empty',
        () {
          expect(supportedImageExtensions, isNotEmpty);
        },
      );
    });

    group('Window Dimensions', () {
      test(
        'Given defaultWindowWidth, When accessed, Then returns expected value',
        () {
          expect(defaultWindowWidth, 1200.0);
        },
      );

      test(
        'Given defaultWindowHeight, When accessed, Then returns expected value',
        () {
          expect(defaultWindowHeight, 800.0);
        },
      );

      test(
        'Given window dimensions, When compared, Then width is greater than height',
        () {
          expect(defaultWindowWidth, greaterThan(defaultWindowHeight));
        },
      );
    });

    group('Default FFmpeg Settings', () {
      test(
        'Given defaultCrf, When accessed, Then returns expected value',
        () {
          expect(defaultCrf, 28.0);
        },
      );

      test(
        'Given defaultHeight, When accessed, Then returns expected value',
        () {
          expect(defaultHeight, 480);
        },
      );

      test(
        'Given defaultFps, When accessed, Then returns expected value',
        () {
          expect(defaultFps, 24);
        },
      );

      test(
        'Given defaultMaxImageWidth, When accessed, Then returns expected value',
        () {
          expect(defaultMaxImageWidth, 800);
        },
      );
    });

    group('Application Title', () {
      test(
        'Given appTitle, When accessed, Then returns NEURALPRESS',
        () {
          expect(appTitle, 'NEURALPRESS');
        },
      );

      test(
        'Given appTitle, When accessed, Then is not empty',
        () {
          expect(appTitle, isNotEmpty);
        },
      );
    });
  });
}
