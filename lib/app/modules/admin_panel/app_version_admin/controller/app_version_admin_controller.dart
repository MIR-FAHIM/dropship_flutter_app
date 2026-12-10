import 'package:get/get.dart';

import '../../../../api_providers/api_manager.dart';
import '../../../../services/auth_service.dart';
import '../model/app_version_admin_model.dart';
import '../repository/app_version_admin_repository.dart';

class AppVersionAdminController extends GetxController {
  AppVersionAdminController({
    required AppVersionAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory AppVersionAdminController.create() => AppVersionAdminController(
    repository: AppVersionAdminRepository(APIManager()),
    authService: Get.find<AuthService>(),
  );

  final AppVersionAdminRepository _repository;
  final AuthService _authService;

  final versions = <AppVersionAdminModel>[].obs;
  final platform = 'all'.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final togglingId = RxnInt();
  final errorMessage = RxnString();
  bool _loaded = false;

  List<AppVersionAdminModel> get visibleVersions => platform.value == 'all'
      ? versions
      : versions.where((v) => v.platform == platform.value).toList();

  /// Called when the drawer page is opened; loads once, then on refresh.
  void ensureLoaded() {
    if (_loaded || isLoading.value) return;
    load();
  }

  String? get _token {
    final token = _authService.currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }

  Future<void> load() async {
    final token = _token;
    if (token == null) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await _repository.list(token);
      if (response is! Map || response['status'] != 'success') {
        throw FormatException(
          response is Map
              ? response['message']?.toString() ?? 'Unable to load versions.'
              : 'Unexpected API response.',
        );
      }
      final data = response['data'];
      final list = data is List ? data : (data is Map ? data['data'] : null);
      versions.assignAll(
        (list is List ? list : const [])
            .whereType<Map>()
            .map((e) => AppVersionAdminModel.fromJson(Map.from(e))),
      );
      _loaded = true;
    } catch (error) {
      errorMessage.value = error.toString().replaceFirst(
        'FormatException: ',
        '',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Returns null on success, otherwise the message to show.
  Future<String?> save(Map<String, String> fields, {int? id}) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    isSaving.value = true;
    try {
      final response = id == null
          ? await _repository.store(fields, token)
          : await _repository.update(id, fields, token);
      if (response['status'] == 'success') {
        await load();
        return null;
      }
      return _messageOf(response);
    } catch (error) {
      return error.toString();
    } finally {
      isSaving.value = false;
    }
  }

  Future<String?> toggle(AppVersionAdminModel version) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    togglingId.value = version.id;
    try {
      final response = await _repository.toggle(version.id, token);
      if (response['status'] == 'success') {
        await load();
        return null;
      }
      return _messageOf(response);
    } catch (error) {
      return error.toString();
    } finally {
      togglingId.value = null;
    }
  }

  String _messageOf(Map<String, dynamic> response) {
    final errors = response['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      return first.toString();
    }
    return response['message']?.toString() ?? 'Request failed.';
  }
}
