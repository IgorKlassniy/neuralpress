/// Application-wide constants for NEURALPRESS.
library;

/// Supported video file extensions for processing.
const List<String> supportedVideoExtensions = [
  '.mp4',
  '.mov',
  '.avi',
  '.mkv',
];

/// Supported image file extensions for processing.
const List<String> supportedImageExtensions = [
  '.jpg',
  '.jpeg',
  '.png',
  '.heic',
];

/// Default window dimensions for the desktop application.
const double defaultWindowWidth = 1200.0;
const double defaultWindowHeight = 800.0;

/// Default FFmpeg settings.
const double defaultCrf = 28.0;
const int defaultHeight = 480;
const int defaultFps = 24;
const int defaultMaxImageWidth = 800;

/// Application title.
const String appTitle = 'NEURALPRESS';
