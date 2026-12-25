import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:injectable/injectable.dart';
import 'package:weaver/core/network/api_endpoint.dart';
import 'package:weaver/core/network/json_api_client.dart';
import 'package:weaver/features/quick_capture/data/quick_capture_repository.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/shared/models/work_item.dart';

@LazySingleton(as: QuickCaptureRepository)
class ApiQuickCaptureRepository implements QuickCaptureRepository {
  ApiQuickCaptureRepository(http.Client client, ApiEndpoint endpoint)
    : _api = JsonApiClient(client, endpoint);

  final JsonApiClient _api;

  @override
  Future<WorkItem> createItem({
    required String spaceId,
    required String statusId,
    required String title,
    String? description,
  }) => _api.post(
    '/work-items',
    {
      'title': title,
      'description': description,
      'parentId': null,
      'statusId': statusId,
      'spaceId': spaceId,
    },
    (json) => WorkItem.fromJson(json as Map<String, dynamic>),
    failureMessage: 'Failed to create work item',
  );

  @override
  Future<WorkItem> setWhen(WorkItem item, String when) => _api.patch(
    '/work-items/${item.id}/details',
    {'when': when, 'expectedVersion': item.version},
    (json) => WorkItem.fromJson(
      (json as Map<String, dynamic>)['item'] as Map<String, dynamic>,
    ),
    failureMessage: 'Failed to set When',
  );

  @override
  Future<void> addUrlLink(String workItemId, String url) =>
      _api.postIgnoringBody('/work-items/$workItemId/url-links', {
        'url': url,
      }, failureMessage: 'Failed to add the link');

  @override
  Future<void> attachFile(String workItemId, SharedFile file) =>
      _api.postMultipart(
        '/work-items/$workItemId/attachments',
        [
          http.MultipartFile.fromBytes(
            'file',
            file.bytes,
            filename: file.fileName,
            contentType: MediaType.parse(file.contentType),
          ),
        ],
        (_) {},
        failureMessage: 'Failed to attach ${file.fileName}',
      );
}
