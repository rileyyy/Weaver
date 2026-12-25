import 'package:flutter/foundation.dart';
import 'package:weaver/features/quick_capture/models/capture_origin.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';

/// What arrived from outside the app, as the Android side delivers it over
/// the `weaver/quick_capture` channel: `Intent.EXTRA_TEXT`,
/// `Intent.EXTRA_SUBJECT` and any shared images.
class SharedPayload {
  const SharedPayload({
    required this.origin,
    this.text,
    this.subject,
    this.files = const [],
  });

  /// Reads the channel's map leniently: a missing or mistyped entry is
  /// treated as absent rather than failing the whole capture, since the
  /// sending app controls what's in the intent.
  factory SharedPayload.fromChannel(Map<Object?, Object?> map) => SharedPayload(
    origin: map['origin'] == 'widget'
        ? CaptureOrigin.widget
        : CaptureOrigin.share,
    text: _nonBlank(map['text']),
    subject: _nonBlank(map['subject']),
    files: [
      for (final file in _list(map['files']))
        if (_file(file) case final SharedFile parsed) parsed,
    ],
  );

  final CaptureOrigin origin;
  final String? text;
  final String? subject;
  final List<SharedFile> files;

  static String? _nonBlank(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static List<Object?> _list(Object? value) =>
      value is List<Object?> ? value : const [];

  static SharedFile? _file(Object? value) {
    if (value is! Map<Object?, Object?>) return null;
    final bytes = value['bytes'];
    if (bytes is! Uint8List || bytes.isEmpty) return null;
    return SharedFile(
      fileName: _nonBlank(value['name']) ?? 'Shared file',
      bytes: bytes,
      contentType:
          _nonBlank(value['contentType']) ?? 'application/octet-stream',
    );
  }
}
