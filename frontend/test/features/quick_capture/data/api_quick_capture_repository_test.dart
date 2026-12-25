import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weaver/features/quick_capture/data/api_quick_capture_repository.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';

import '../../../core/network/fakes/fixed_api_endpoint.dart';
import '../../../shared/fakes/work_items.dart';

const _endpoint = FixedApiEndpoint('http://backend.test/api');

Map<String, Object?> _itemJson({int version = 1}) => {
  'id': 'item-1',
  'number': 7,
  'spaceId': 'home',
  'parentId': null,
  'title': 'Soup',
  'statusId': 'todo',
  'createdAtUtc': '2026-12-25T10:00:00Z',
  'updatedAtUtc': '2026-12-25T10:00:00Z',
  'version': version,
};

http.Response _json(Object body, {int statusCode = 200}) => http.Response(
  jsonEncode(body),
  statusCode,
  headers: {'content-type': 'application/json'},
);

void main() {
  late List<http.BaseRequest> sent;

  ApiQuickCaptureRepository repository(http.Response Function() respond) {
    sent = [];
    return ApiQuickCaptureRepository(
      MockClient((request) async {
        sent.add(request);
        return respond();
      }),
      _endpoint,
    );
  }

  test('creates a top-level item in the given Space', () async {
    final item = await repository(
      () => _json(_itemJson(), statusCode: 201),
    ).createItem(spaceId: 'home', statusId: 'todo', title: 'Soup');

    final request = sent.single as http.Request;
    expect(request.method, 'POST');
    expect(request.url.path, '/api/work-items');
    expect(jsonDecode(request.body), {
      'title': 'Soup',
      'description': null,
      'parentId': null,
      'statusId': 'todo',
      'spaceId': 'home',
    });
    expect(item.number, 7);
  });

  test(
    "sets When with the item's version and reads the written item",
    () async {
      final updated = await repository(
        () =>
            _json({'item': _itemJson(version: 2), 'changedFields': <String>[]}),
      ).setWhen(workItem('item-1', version: 1), 'next week');

      final request = sent.single as http.Request;
      expect(request.method, 'PATCH');
      expect(request.url.path, '/api/work-items/item-1/details');
      expect(jsonDecode(request.body), {
        'when': 'next week',
        'expectedVersion': 1,
      });
      expect(updated.version, 2);
    },
  );

  test('adds the URL link', () async {
    await repository(
      () => _json({'id': 'l1'}, statusCode: 201),
    ).addUrlLink('item-1', 'https://example.com');

    final request = sent.single as http.Request;
    expect(request.url.path, '/api/work-items/item-1/url-links');
    expect(jsonDecode(request.body), {'url': 'https://example.com'});
  });

  test('uploads a shared file as multipart', () async {
    await repository(() => _json({'id': 'a1'}, statusCode: 201)).attachFile(
      'item-1',
      SharedFile(
        fileName: 'photo.jpg',
        bytes: utf8.encode('jpeg bytes'),
        contentType: 'image/jpeg',
      ),
    );

    final request = sent.single as http.Request;
    expect(request.url.path, '/api/work-items/item-1/attachments');
    expect(request.headers['content-type'], startsWith('multipart/form-data'));
    expect(request.body, contains('name="file"; filename="photo.jpg"'));
    expect(request.body, contains('content-type: image/jpeg'));
  });
}
