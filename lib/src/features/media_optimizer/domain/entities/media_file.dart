import 'package:equatable/equatable.dart';

enum MediaFileStatus {
  pending,
  processing,
  completed,
  failed,
}

class MediaFile extends Equatable {
  final String id;
  final String path;
  final MediaFileStatus status;
  final String? outputVideoPath;
  final String? outputImagePath;
  final String? errorMessage;

  const MediaFile({
    required this.id,
    required this.path,
    this.status = MediaFileStatus.pending,
    this.outputVideoPath,
    this.outputImagePath,
    this.errorMessage,
  });

  // Метод copyWith вручную (то, что делал freezed)
  MediaFile copyWith({
    String? id,
    String? path,
    MediaFileStatus? status,
    String? outputVideoPath,
    String? outputImagePath,
    String? errorMessage,
  }) {
    return MediaFile(
      id: id ?? this.id,
      path: path ?? this.path,
      status: status ?? this.status,
      outputVideoPath: outputVideoPath ?? this.outputVideoPath,
      outputImagePath: outputImagePath ?? this.outputImagePath,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [id, path, status, outputVideoPath, outputImagePath, errorMessage];
}
