// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {

 String get message;
/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureCopyWith<Failure> get copyWith => _$FailureCopyWithImpl<Failure>(this as Failure, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'Failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $FailureCopyWith<$Res>  {
  factory $FailureCopyWith(Failure value, $Res Function(Failure) _then) = _$FailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$FailureCopyWithImpl<$Res>
    implements $FailureCopyWith<$Res> {
  _$FailureCopyWithImpl(this._self, this._then);

  final Failure _self;
  final $Res Function(Failure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,}) {
  return _then(_self.copyWith(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FFmpegFailure value)?  ffmpeg,TResult Function( FileSystemFailure value)?  fileSystem,TResult Function( ManifestFailure value)?  manifest,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FFmpegFailure() when ffmpeg != null:
return ffmpeg(_that);case FileSystemFailure() when fileSystem != null:
return fileSystem(_that);case ManifestFailure() when manifest != null:
return manifest(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FFmpegFailure value)  ffmpeg,required TResult Function( FileSystemFailure value)  fileSystem,required TResult Function( ManifestFailure value)  manifest,}){
final _that = this;
switch (_that) {
case FFmpegFailure():
return ffmpeg(_that);case FileSystemFailure():
return fileSystem(_that);case ManifestFailure():
return manifest(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FFmpegFailure value)?  ffmpeg,TResult? Function( FileSystemFailure value)?  fileSystem,TResult? Function( ManifestFailure value)?  manifest,}){
final _that = this;
switch (_that) {
case FFmpegFailure() when ffmpeg != null:
return ffmpeg(_that);case FileSystemFailure() when fileSystem != null:
return fileSystem(_that);case ManifestFailure() when manifest != null:
return manifest(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String message,  String? stderr)?  ffmpeg,TResult Function( String message,  String? path)?  fileSystem,TResult Function( String message,  String? manifestPath)?  manifest,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FFmpegFailure() when ffmpeg != null:
return ffmpeg(_that.message,_that.stderr);case FileSystemFailure() when fileSystem != null:
return fileSystem(_that.message,_that.path);case ManifestFailure() when manifest != null:
return manifest(_that.message,_that.manifestPath);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String message,  String? stderr)  ffmpeg,required TResult Function( String message,  String? path)  fileSystem,required TResult Function( String message,  String? manifestPath)  manifest,}) {final _that = this;
switch (_that) {
case FFmpegFailure():
return ffmpeg(_that.message,_that.stderr);case FileSystemFailure():
return fileSystem(_that.message,_that.path);case ManifestFailure():
return manifest(_that.message,_that.manifestPath);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String message,  String? stderr)?  ffmpeg,TResult? Function( String message,  String? path)?  fileSystem,TResult? Function( String message,  String? manifestPath)?  manifest,}) {final _that = this;
switch (_that) {
case FFmpegFailure() when ffmpeg != null:
return ffmpeg(_that.message,_that.stderr);case FileSystemFailure() when fileSystem != null:
return fileSystem(_that.message,_that.path);case ManifestFailure() when manifest != null:
return manifest(_that.message,_that.manifestPath);case _:
  return null;

}
}

}

/// @nodoc


class FFmpegFailure implements Failure {
  const FFmpegFailure({required this.message, this.stderr});
  

@override final  String message;
 final  String? stderr;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FFmpegFailureCopyWith<FFmpegFailure> get copyWith => _$FFmpegFailureCopyWithImpl<FFmpegFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FFmpegFailure&&(identical(other.message, message) || other.message == message)&&(identical(other.stderr, stderr) || other.stderr == stderr));
}


@override
int get hashCode => Object.hash(runtimeType,message,stderr);

@override
String toString() {
  return 'Failure.ffmpeg(message: $message, stderr: $stderr)';
}


}

/// @nodoc
abstract mixin class $FFmpegFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $FFmpegFailureCopyWith(FFmpegFailure value, $Res Function(FFmpegFailure) _then) = _$FFmpegFailureCopyWithImpl;
@override @useResult
$Res call({
 String message, String? stderr
});




}
/// @nodoc
class _$FFmpegFailureCopyWithImpl<$Res>
    implements $FFmpegFailureCopyWith<$Res> {
  _$FFmpegFailureCopyWithImpl(this._self, this._then);

  final FFmpegFailure _self;
  final $Res Function(FFmpegFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? stderr = freezed,}) {
  return _then(FFmpegFailure(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,stderr: freezed == stderr ? _self.stderr : stderr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class FileSystemFailure implements Failure {
  const FileSystemFailure({required this.message, this.path});
  

@override final  String message;
 final  String? path;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FileSystemFailureCopyWith<FileSystemFailure> get copyWith => _$FileSystemFailureCopyWithImpl<FileSystemFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FileSystemFailure&&(identical(other.message, message) || other.message == message)&&(identical(other.path, path) || other.path == path));
}


@override
int get hashCode => Object.hash(runtimeType,message,path);

@override
String toString() {
  return 'Failure.fileSystem(message: $message, path: $path)';
}


}

/// @nodoc
abstract mixin class $FileSystemFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $FileSystemFailureCopyWith(FileSystemFailure value, $Res Function(FileSystemFailure) _then) = _$FileSystemFailureCopyWithImpl;
@override @useResult
$Res call({
 String message, String? path
});




}
/// @nodoc
class _$FileSystemFailureCopyWithImpl<$Res>
    implements $FileSystemFailureCopyWith<$Res> {
  _$FileSystemFailureCopyWithImpl(this._self, this._then);

  final FileSystemFailure _self;
  final $Res Function(FileSystemFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? path = freezed,}) {
  return _then(FileSystemFailure(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ManifestFailure implements Failure {
  const ManifestFailure({required this.message, this.manifestPath});
  

@override final  String message;
 final  String? manifestPath;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManifestFailureCopyWith<ManifestFailure> get copyWith => _$ManifestFailureCopyWithImpl<ManifestFailure>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManifestFailure&&(identical(other.message, message) || other.message == message)&&(identical(other.manifestPath, manifestPath) || other.manifestPath == manifestPath));
}


@override
int get hashCode => Object.hash(runtimeType,message,manifestPath);

@override
String toString() {
  return 'Failure.manifest(message: $message, manifestPath: $manifestPath)';
}


}

/// @nodoc
abstract mixin class $ManifestFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $ManifestFailureCopyWith(ManifestFailure value, $Res Function(ManifestFailure) _then) = _$ManifestFailureCopyWithImpl;
@override @useResult
$Res call({
 String message, String? manifestPath
});




}
/// @nodoc
class _$ManifestFailureCopyWithImpl<$Res>
    implements $ManifestFailureCopyWith<$Res> {
  _$ManifestFailureCopyWithImpl(this._self, this._then);

  final ManifestFailure _self;
  final $Res Function(ManifestFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? manifestPath = freezed,}) {
  return _then(ManifestFailure(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,manifestPath: freezed == manifestPath ? _self.manifestPath : manifestPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
