// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:weaver/core/di/network_module.dart' as _i561;
import 'package:weaver/core/network/api_endpoint.dart' as _i202;
import 'package:weaver/core/network/flutter_secure_server_origin_store.dart'
    as _i781;
import 'package:weaver/core/network/server_origin_store.dart' as _i936;
import 'package:weaver/core/network/server_settings.dart' as _i577;
import 'package:weaver/core/theme/appearance_store.dart' as _i996;
import 'package:weaver/core/theme/appearance_view_model.dart' as _i703;
import 'package:weaver/core/theme/flutter_secure_appearance_store.dart'
    as _i880;
import 'package:weaver/features/account/change_password_view_model.dart'
    as _i856;
import 'package:weaver/features/account/data/account_repository.dart' as _i553;
import 'package:weaver/features/account/data/api_account_repository.dart'
    as _i995;
import 'package:weaver/features/admin/admin_audit_log_view_model.dart' as _i841;
import 'package:weaver/features/admin/agent_admin_view_model.dart' as _i588;
import 'package:weaver/features/admin/agent_keys_view_model.dart' as _i841;
import 'package:weaver/features/admin/custom_field_admin_view_model.dart'
    as _i285;
import 'package:weaver/features/admin/data/admin_audit_log_repository.dart'
    as _i623;
import 'package:weaver/features/admin/data/agent_admin_repository.dart' as _i6;
import 'package:weaver/features/admin/data/api_admin_audit_log_repository.dart'
    as _i720;
import 'package:weaver/features/admin/data/api_agent_admin_repository.dart'
    as _i705;
import 'package:weaver/features/admin/data/api_custom_field_admin_repository.dart'
    as _i977;
import 'package:weaver/features/admin/data/api_lookup_admin_repository.dart'
    as _i427;
import 'package:weaver/features/admin/data/api_run_report_repository.dart'
    as _i337;
import 'package:weaver/features/admin/data/api_server_settings_admin_repository.dart'
    as _i365;
import 'package:weaver/features/admin/data/api_space_admin_repository.dart'
    as _i775;
import 'package:weaver/features/admin/data/api_status_admin_repository.dart'
    as _i550;
import 'package:weaver/features/admin/data/api_user_admin_repository.dart'
    as _i756;
import 'package:weaver/features/admin/data/custom_field_admin_repository.dart'
    as _i1046;
import 'package:weaver/features/admin/data/lookup_admin_repository.dart'
    as _i377;
import 'package:weaver/features/admin/data/run_report_repository.dart'
    as _i1065;
import 'package:weaver/features/admin/data/server_settings_admin_repository.dart'
    as _i300;
import 'package:weaver/features/admin/data/space_admin_repository.dart'
    as _i447;
import 'package:weaver/features/admin/data/status_admin_repository.dart'
    as _i224;
import 'package:weaver/features/admin/data/user_admin_repository.dart' as _i290;
import 'package:weaver/features/admin/lookup_admin_view_model.dart' as _i281;
import 'package:weaver/features/admin/models/lookup_kind.dart' as _i54;
import 'package:weaver/features/admin/run_reports_view_model.dart' as _i185;
import 'package:weaver/features/admin/server_settings_admin_view_model.dart'
    as _i338;
import 'package:weaver/features/admin/space_admin_view_model.dart' as _i742;
import 'package:weaver/features/admin/space_history_view_model.dart' as _i903;
import 'package:weaver/features/admin/status_admin_view_model.dart' as _i609;
import 'package:weaver/features/admin/user_admin_view_model.dart' as _i486;
import 'package:weaver/features/auth/auth_view_model.dart' as _i6;
import 'package:weaver/features/auth/data/api_auth_repository.dart' as _i461;
import 'package:weaver/features/auth/data/auth_repository.dart' as _i899;
import 'package:weaver/features/auth/data/auth_session_store.dart' as _i605;
import 'package:weaver/features/auth/data/flutter_secure_token_store.dart'
    as _i347;
import 'package:weaver/features/auth/data/secure_token_store.dart' as _i54;
import 'package:weaver/features/board/agenda_view_model.dart' as _i1031;
import 'package:weaver/features/board/backlog_view_model.dart' as _i38;
import 'package:weaver/features/board/board_view_model.dart' as _i314;
import 'package:weaver/features/board/data/api_board_repository.dart' as _i436;
import 'package:weaver/features/board/data/api_calendar_repository.dart'
    as _i13;
import 'package:weaver/features/board/data/api_trash_repository.dart' as _i797;
import 'package:weaver/features/board/data/api_view_repository.dart' as _i518;
import 'package:weaver/features/board/data/backlog_repository.dart' as _i885;
import 'package:weaver/features/board/data/backlog_repository_module.dart'
    as _i61;
import 'package:weaver/features/board/data/board_repository.dart' as _i522;
import 'package:weaver/features/board/data/calendar_repository.dart' as _i35;
import 'package:weaver/features/board/data/flutter_secure_hierarchy_column_widths_store.dart'
    as _i923;
import 'package:weaver/features/board/data/flutter_secure_last_shown_store.dart'
    as _i516;
import 'package:weaver/features/board/data/hierarchy_column_widths_store.dart'
    as _i957;
import 'package:weaver/features/board/data/last_shown_store.dart' as _i18;
import 'package:weaver/features/board/data/last_shown_tracker.dart' as _i1051;
import 'package:weaver/features/board/data/trash_repository.dart' as _i1009;
import 'package:weaver/features/board/data/view_repository.dart' as _i522;
import 'package:weaver/features/board/repeating_items_view_model.dart' as _i87;
import 'package:weaver/features/board/saved_views_view_model.dart' as _i726;
import 'package:weaver/features/board/trash_view_model.dart' as _i773;
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths_view_model.dart'
    as _i835;
import 'package:weaver/features/quick_capture/data/api_quick_capture_repository.dart'
    as _i216;
import 'package:weaver/features/quick_capture/data/capture_inbox.dart' as _i634;
import 'package:weaver/features/quick_capture/data/capture_space_store.dart'
    as _i792;
import 'package:weaver/features/quick_capture/data/flutter_secure_capture_space_store.dart'
    as _i832;
import 'package:weaver/features/quick_capture/data/platform_capture_inbox.dart'
    as _i235;
import 'package:weaver/features/quick_capture/data/quick_capture_repository.dart'
    as _i806;
import 'package:weaver/features/quick_capture/quick_capture_view_model.dart'
    as _i368;
import 'package:weaver/features/work_item_detail/data/api_space_move_repository.dart'
    as _i758;
import 'package:weaver/features/work_item_detail/data/api_work_item_attachment_repository.dart'
    as _i907;
import 'package:weaver/features/work_item_detail/data/api_work_item_detail_repository.dart'
    as _i335;
import 'package:weaver/features/work_item_detail/data/api_work_item_history_repository.dart'
    as _i511;
import 'package:weaver/features/work_item_detail/data/attachment_camera.dart'
    as _i52;
import 'package:weaver/features/work_item_detail/data/attachment_files.dart'
    as _i418;
import 'package:weaver/features/work_item_detail/data/file_picker_attachment_files.dart'
    as _i868;
import 'package:weaver/features/work_item_detail/data/image_picker_attachment_camera.dart'
    as _i714;
import 'package:weaver/features/work_item_detail/data/space_move_repository.dart'
    as _i222;
import 'package:weaver/features/work_item_detail/data/work_item_attachment_repository.dart'
    as _i454;
import 'package:weaver/features/work_item_detail/data/work_item_detail_repository.dart'
    as _i982;
import 'package:weaver/features/work_item_detail/data/work_item_history_repository.dart'
    as _i814;
import 'package:weaver/features/work_item_detail/repeat_settings_view_model.dart'
    as _i60;
import 'package:weaver/features/work_item_detail/space_move_view_model.dart'
    as _i747;
import 'package:weaver/features/work_item_detail/work_item_attachments_view_model.dart'
    as _i798;
import 'package:weaver/features/work_item_detail/work_item_detail_view_model.dart'
    as _i194;
import 'package:weaver/features/work_item_detail/work_item_history_view_model.dart'
    as _i415;
import 'package:weaver/shared/data/api_space_repository.dart' as _i796;
import 'package:weaver/shared/data/api_status_repository.dart' as _i209;
import 'package:weaver/shared/data/api_type_repository.dart' as _i601;
import 'package:weaver/shared/data/api_user_directory_repository.dart' as _i982;
import 'package:weaver/shared/data/api_work_item_search_repository.dart'
    as _i607;
import 'package:weaver/shared/data/current_user.dart' as _i875;
import 'package:weaver/shared/data/space_repository.dart' as _i600;
import 'package:weaver/shared/data/status_repository.dart' as _i770;
import 'package:weaver/shared/data/type_repository.dart' as _i930;
import 'package:weaver/shared/data/user_directory_repository.dart' as _i562;
import 'package:weaver/shared/data/work_item_search_repository.dart' as _i871;
import 'package:weaver/shared/data/work_item_store.dart' as _i723;
import 'package:weaver/shared/data/work_item_store_module.dart' as _i996;
import 'package:weaver/shared/recurrence/data/api_recurrence_repository.dart'
    as _i919;
import 'package:weaver/shared/recurrence/data/recurrence_repository.dart'
    as _i65;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final workItemStoreModule = _$WorkItemStoreModule();
    final networkModule = _$NetworkModule();
    final backlogRepositoryModule = _$BacklogRepositoryModule();
    gh.lazySingleton<_i723.WorkItemStore>(
      () => workItemStoreModule.workItemStore(),
    );
    gh.lazySingleton<_i54.SecureTokenStore>(
      () => _i347.FlutterSecureTokenStore(),
    );
    gh.lazySingleton<_i936.ServerOriginStore>(
      () => _i781.FlutterSecureServerOriginStore(),
    );
    gh.lazySingleton<_i18.LastShownStore>(
      () => _i516.FlutterSecureLastShownStore(),
    );
    gh.lazySingleton<_i957.HierarchyColumnWidthsStore>(
      () => _i923.FlutterSecureHierarchyColumnWidthsStore(),
    );
    gh.lazySingleton<_i519.Client>(
      () => networkModule.rawHttpClient,
      instanceName: 'rawHttpClient',
    );
    gh.lazySingleton<_i418.AttachmentFiles>(
      () => _i868.FilePickerAttachmentFiles(),
    );
    gh.lazySingleton<_i634.CaptureInbox>(() => _i235.PlatformCaptureInbox());
    gh.lazySingleton<_i792.CaptureSpaceStore>(
      () => _i832.FlutterSecureCaptureSpaceStore(),
    );
    gh.lazySingleton<_i52.AttachmentCamera>(
      () => _i714.ImagePickerAttachmentCamera(),
    );
    gh.lazySingleton<_i996.AppearanceStore>(
      () => _i880.FlutterSecureAppearanceStore(),
    );
    gh.lazySingleton<_i577.ServerSettings>(
      () => _i577.ServerSettings(gh<_i936.ServerOriginStore>()),
    );
    gh.factory<_i202.ApiEndpoint>(
      () => networkModule.apiEndpoint(gh<_i577.ServerSettings>()),
    );
    gh.lazySingleton<_i835.HierarchyColumnWidthsViewModel>(
      () => _i835.HierarchyColumnWidthsViewModel(
        gh<_i957.HierarchyColumnWidthsStore>(),
      ),
    );
    gh.lazySingleton<_i703.AppearanceViewModel>(
      () => _i703.AppearanceViewModel(gh<_i996.AppearanceStore>()),
    );
    gh.lazySingleton<_i899.AuthRepository>(
      () => _i461.ApiAuthRepository(
        gh<_i519.Client>(instanceName: 'rawHttpClient'),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i605.AuthSessionStore>(
      () => _i605.AuthSessionStore(
        gh<_i899.AuthRepository>(),
        gh<_i54.SecureTokenStore>(),
      ),
    );
    gh.lazySingleton<_i519.Client>(
      () => networkModule.httpClient(
        gh<_i519.Client>(instanceName: 'rawHttpClient'),
        gh<_i605.AuthSessionStore>(),
      ),
    );
    gh.factory<_i6.AuthViewModel>(
      () => _i6.AuthViewModel(
        gh<_i899.AuthRepository>(),
        gh<_i605.AuthSessionStore>(),
        gh<_i577.ServerSettings>(),
      ),
    );
    gh.factory<_i875.CurrentUser>(
      () => networkModule.currentUser(gh<_i605.AuthSessionStore>()),
    );
    gh.lazySingleton<_i770.StatusRepository>(
      () => _i209.ApiStatusRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i1065.RunReportRepository>(
      () => _i337.ApiRunReportRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i447.SpaceAdminRepository>(
      () => _i775.ApiSpaceAdminRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i623.AdminAuditLogRepository>(
      () => _i720.ApiAdminAuditLogRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i522.ViewRepository>(
      () =>
          _i518.ApiViewRepository(gh<_i519.Client>(), gh<_i202.ApiEndpoint>()),
    );
    gh.lazySingleton<_i871.WorkItemSearchRepository>(
      () => _i607.ApiWorkItemSearchRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i35.CalendarRepository>(
      () => _i13.ApiCalendarRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i814.WorkItemHistoryRepository>(
      () => _i511.ApiWorkItemHistoryRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.factory<_i185.RunReportsViewModel>(
      () => _i185.RunReportsViewModel(gh<_i1065.RunReportRepository>()),
    );
    gh.lazySingleton<_i65.RecurrenceRepository>(
      () => _i919.ApiRecurrenceRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i454.WorkItemAttachmentRepository>(
      () => _i907.ApiWorkItemAttachmentRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i1009.TrashRepository>(
      () =>
          _i797.ApiTrashRepository(gh<_i519.Client>(), gh<_i202.ApiEndpoint>()),
    );
    gh.factory<_i726.SavedViewsViewModel>(
      () => _i726.SavedViewsViewModel(gh<_i522.ViewRepository>()),
    );
    gh.lazySingleton<_i562.UserDirectoryRepository>(
      () => _i982.ApiUserDirectoryRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.factory<_i773.TrashViewModel>(
      () => _i773.TrashViewModel(gh<_i1009.TrashRepository>()),
    );
    gh.lazySingleton<_i600.SpaceRepository>(
      () =>
          _i796.ApiSpaceRepository(gh<_i519.Client>(), gh<_i202.ApiEndpoint>()),
    );
    gh.lazySingleton<_i1046.CustomFieldAdminRepository>(
      () => _i977.ApiCustomFieldAdminRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i553.AccountRepository>(
      () => _i995.ApiAccountRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i806.QuickCaptureRepository>(
      () => _i216.ApiQuickCaptureRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.factory<_i1031.AgendaViewModel>(
      () => _i1031.AgendaViewModel(gh<_i35.CalendarRepository>()),
    );
    gh.lazySingleton<_i300.ServerSettingsAdminRepository>(
      () => _i365.ApiServerSettingsAdminRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
      ),
    );
    gh.lazySingleton<_i930.TypeRepository>(
      () =>
          _i601.ApiTypeRepository(gh<_i519.Client>(), gh<_i202.ApiEndpoint>()),
    );
    gh.factory<_i856.ChangePasswordViewModel>(
      () => _i856.ChangePasswordViewModel(
        gh<_i553.AccountRepository>(),
        gh<_i605.AuthSessionStore>(),
      ),
    );
    gh.lazySingleton<_i522.BoardRepository>(
      () => _i436.ApiBoardRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
        gh<_i770.StatusRepository>(),
        gh<_i930.TypeRepository>(),
        gh<_i562.UserDirectoryRepository>(),
        gh<_i600.SpaceRepository>(),
      ),
    );
    gh.factory<_i1051.LastShownTracker>(
      () => _i1051.LastShownTracker(
        gh<_i18.LastShownStore>(),
        gh<_i875.CurrentUser>(),
      ),
    );
    gh.lazySingleton<_i6.AgentAdminRepository>(
      () => _i705.ApiAgentAdminRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
        gh<_i562.UserDirectoryRepository>(),
      ),
    );
    gh.factory<_i798.WorkItemAttachmentsViewModel>(
      () => _i798.WorkItemAttachmentsViewModel(
        gh<_i454.WorkItemAttachmentRepository>(),
        gh<_i418.AttachmentFiles>(),
        gh<_i52.AttachmentCamera>(),
      ),
    );
    gh.factory<_i87.RepeatingItemsViewModel>(
      () => _i87.RepeatingItemsViewModel(gh<_i65.RecurrenceRepository>()),
    );
    gh.factory<_i60.RepeatSettingsViewModel>(
      () => _i60.RepeatSettingsViewModel(gh<_i65.RecurrenceRepository>()),
    );
    gh.factoryParam<_i903.SpaceHistoryViewModel, String, dynamic>(
      (spaceId, _) => _i903.SpaceHistoryViewModel(
        gh<_i447.SpaceAdminRepository>(),
        spaceId,
      ),
    );
    gh.factory<_i841.AdminAuditLogViewModel>(
      () => _i841.AdminAuditLogViewModel(gh<_i623.AdminAuditLogRepository>()),
    );
    gh.factory<_i314.BoardViewModel>(
      () => _i314.BoardViewModel(
        gh<_i522.BoardRepository>(),
        gh<_i723.WorkItemStore>(),
        gh<_i522.ViewRepository>(),
      ),
    );
    gh.lazySingleton<_i224.StatusAdminRepository>(
      () => _i550.ApiStatusAdminRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
        gh<_i770.StatusRepository>(),
      ),
    );
    gh.lazySingleton<_i290.UserAdminRepository>(
      () => _i756.ApiUserAdminRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
        gh<_i562.UserDirectoryRepository>(),
      ),
    );
    gh.lazySingleton<_i982.WorkItemDetailRepository>(
      () => _i335.ApiWorkItemDetailRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
        gh<_i770.StatusRepository>(),
        gh<_i930.TypeRepository>(),
        gh<_i562.UserDirectoryRepository>(),
        gh<_i871.WorkItemSearchRepository>(),
      ),
    );
    gh.factory<_i368.QuickCaptureViewModel>(
      () => _i368.QuickCaptureViewModel(
        gh<_i600.SpaceRepository>(),
        gh<_i770.StatusRepository>(),
        gh<_i806.QuickCaptureRepository>(),
        gh<_i792.CaptureSpaceStore>(),
        gh<_i875.CurrentUser>(),
      ),
    );
    gh.lazySingleton<_i377.LookupAdminRepository>(
      () => _i427.ApiLookupAdminRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
        gh<_i930.TypeRepository>(),
      ),
    );
    gh.factoryParam<_i281.LookupAdminViewModel, _i54.LookupKind, dynamic>(
      (kind, _) =>
          _i281.LookupAdminViewModel(gh<_i377.LookupAdminRepository>(), kind),
    );
    gh.factory<_i415.WorkItemHistoryViewModel>(
      () =>
          _i415.WorkItemHistoryViewModel(gh<_i814.WorkItemHistoryRepository>()),
    );
    gh.factory<_i588.AgentAdminViewModel>(
      () => _i588.AgentAdminViewModel(gh<_i6.AgentAdminRepository>()),
    );
    gh.factory<_i338.ServerSettingsAdminViewModel>(
      () => _i338.ServerSettingsAdminViewModel(
        gh<_i300.ServerSettingsAdminRepository>(),
      ),
    );
    gh.factory<_i742.SpaceAdminViewModel>(
      () => _i742.SpaceAdminViewModel(gh<_i447.SpaceAdminRepository>()),
    );
    gh.factoryParam<_i285.CustomFieldAdminViewModel, String, dynamic>(
      (typeId, _) => _i285.CustomFieldAdminViewModel(
        gh<_i1046.CustomFieldAdminRepository>(),
        typeId,
      ),
    );
    gh.lazySingleton<_i885.BacklogRepository>(
      () => backlogRepositoryModule.backlogRepository(
        gh<_i522.BoardRepository>(),
      ),
    );
    gh.factory<_i486.UserAdminViewModel>(
      () => _i486.UserAdminViewModel(
        gh<_i290.UserAdminRepository>(),
        gh<_i875.CurrentUser>(),
      ),
    );
    gh.factoryParam<_i841.AgentKeysViewModel, String, dynamic>(
      (agentId, _) =>
          _i841.AgentKeysViewModel(gh<_i6.AgentAdminRepository>(), agentId),
    );
    gh.lazySingleton<_i222.SpaceMoveRepository>(
      () => _i758.ApiSpaceMoveRepository(
        gh<_i519.Client>(),
        gh<_i202.ApiEndpoint>(),
        gh<_i982.WorkItemDetailRepository>(),
        gh<_i600.SpaceRepository>(),
      ),
    );
    gh.factory<_i609.StatusAdminViewModel>(
      () => _i609.StatusAdminViewModel(gh<_i224.StatusAdminRepository>()),
    );
    gh.factory<_i194.WorkItemDetailViewModel>(
      () => _i194.WorkItemDetailViewModel(
        gh<_i982.WorkItemDetailRepository>(),
        gh<_i875.CurrentUser>(),
        gh<_i723.WorkItemStore>(),
      ),
    );
    gh.factory<_i747.SpaceMoveViewModel>(
      () => _i747.SpaceMoveViewModel(
        gh<_i222.SpaceMoveRepository>(),
        gh<_i723.WorkItemStore>(),
      ),
    );
    gh.factory<_i38.BacklogViewModel>(
      () => _i38.BacklogViewModel(
        gh<_i885.BacklogRepository>(),
        gh<_i723.WorkItemStore>(),
      ),
    );
    return this;
  }
}

class _$WorkItemStoreModule extends _i996.WorkItemStoreModule {}

class _$NetworkModule extends _i561.NetworkModule {}

class _$BacklogRepositoryModule extends _i61.BacklogRepositoryModule {}
