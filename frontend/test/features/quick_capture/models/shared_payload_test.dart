import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/quick_capture/models/capture_origin.dart';
import 'package:weaver/features/quick_capture/models/shared_payload.dart';

void main() {
  test('reads text, subject and files from the channel map', () {
    final payload = SharedPayload.fromChannel({
      'origin': 'share',
      'text': 'https://example.com',
      'subject': 'Example',
      'files': [
        {
          'name': 'photo.jpg',
          'contentType': 'image/jpeg',
          'bytes': Uint8List.fromList([1, 2, 3]),
        },
      ],
    });

    expect(payload.origin, CaptureOrigin.share);
    expect(payload.text, 'https://example.com');
    expect(payload.subject, 'Example');
    expect(payload.files.single.fileName, 'photo.jpg');
    expect(payload.files.single.contentType, 'image/jpeg');
    expect(payload.files.single.bytes, [1, 2, 3]);
  });

  test('the widget origin is recognised', () {
    final payload = SharedPayload.fromChannel({'origin': 'widget'});

    expect(payload.origin, CaptureOrigin.widget);
    expect(payload.text, isNull);
    expect(payload.files, isEmpty);
  });

  test('blank or mistyped entries count as absent', () {
    final payload = SharedPayload.fromChannel({
      'text': '   ',
      'subject': 42,
      'files': 'not a list',
    });

    expect(payload.origin, CaptureOrigin.share);
    expect(payload.text, isNull);
    expect(payload.subject, isNull);
    expect(payload.files, isEmpty);
  });

  test('a file without bytes is dropped; one without a name gets one', () {
    final payload = SharedPayload.fromChannel({
      'files': [
        {'name': 'empty.png', 'bytes': Uint8List(0)},
        {
          'bytes': Uint8List.fromList([9]),
        },
        'junk',
      ],
    });

    expect(payload.files, hasLength(1));
    expect(payload.files.single.fileName, 'Shared file');
    expect(payload.files.single.contentType, 'application/octet-stream');
  });
}
