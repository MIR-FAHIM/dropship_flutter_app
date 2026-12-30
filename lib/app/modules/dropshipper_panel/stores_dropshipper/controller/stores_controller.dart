import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../model/vendor_store.dart';
import '../repository/stores_dropshipper_repository.dart';

/// All Store: every vendor's store, with search and type.
class StoresController extends GetxController {
  StoresController(this._repository, this.root);

  final StoresDropshipperRepository _repository;
  final RootDropshipperController root;

  /// Null until they were loaded once.
  final stores = Rxn<List<VendorStore>>();
  final loading = true.obs;

  final searchField = TextEditingController();
  final search = ''.obs;

  /// Empty: every type.
  final type = ''.obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  @override
  void onClose() {
    searchField.dispose();
    super.onClose();
  }

  Future<void> load() async {
    if (stores.value == null) loading.value = true;
    final reply = await _repository.stores();
    if (isClosed) return;
    loading.value = false;
    if (reply.ok) {
      stores.value = asRows(reply.data).map(VendorStore.fromJson).toList();
    }
  }

  /// Type → how many stores.
  Map<String, int> get types {
    final counts = <String, int>{};
    for (final store in stores.value ?? const <VendorStore>[]) {
      if (store.type.isEmpty) continue;
      counts[store.type] = (counts[store.type] ?? 0) + 1;
    }
    return counts;
  }

  List<VendorStore> get visible {
    final wanted = search.value.trim().toLowerCase();
    return [
      for (final store in stores.value ?? const <VendorStore>[])
        if ((type.isEmpty || store.type == type.value) && store.matches(wanted))
          store,
    ];
  }

  void reset() {
    searchField.clear();
    search.value = '';
    type.value = '';
  }
}
