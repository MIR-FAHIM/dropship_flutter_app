import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../model/courier_tracking.dart';
import '../repository/orders_dropshipper_repository.dart';

/// Track Order: any parcel by its Consignment ID.
class OrderTrackingController extends GetxController {
  OrderTrackingController(this._repository, this.root);

  final OrdersDropshipperRepository _repository;
  final RootDropshipperController root;

  final field = TextEditingController();
  final parcel = Rxn<ParcelTracking>();
  final loading = false.obs;

  /// Wrong text in the box.
  final inputProblem = ''.obs;

  /// Why nothing was found.
  final problem = ''.obs;

  String _id = '';
  int _request = 0;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    field.dispose();
    super.onClose();
  }

  static String clean(String text) =>
      text.trim().replaceFirst(RegExp('^#'), '').toUpperCase();

  void _opened(String path) {
    final uri = Uri.parse(path);
    if (uri.path != DropshipperPaths.track) return;
    _id = clean(uri.queryParameters['consignment_id'] ?? '');
    field.text = _id;
    inputProblem.value = '';
    problem.value = '';
    parcel.value = null;
    loading.value = false;
    _request++;
    if (_id.isNotEmpty) unawaited(load());
  }

  void submit() {
    final id = clean(field.text);
    if (!RegExp(r'^[A-Z0-9_-]{1,100}$').hasMatch(id)) {
      inputProblem.value = id.isEmpty
          ? 'Enter a Consignment ID to track your order.'
          : 'Use only letters, numbers, hyphens or underscores.';
      return;
    }
    inputProblem.value = '';
    root.tracker.track('tracking.search');
    if (id == _id) {
      unawaited(load());
    } else {
      root.open(DropshipperPaths.trackParcel(id));
    }
  }

  Future<void> load() async {
    final request = ++_request;
    loading.value = true;
    problem.value = '';
    final reply = await _repository.track(_id);
    if (isClosed || request != _request) return;
    loading.value = false;
    parcel.value = reply.ok ? ParcelTracking.parse(reply.dataMap) : null;
    if (parcel.value != null) return;
    problem.value = reply.ok || reply.status == 404
        ? 'এই Consignment ID দিয়ে কোনো পার্সেল পাওয়া যায়নি। নম্বরটি মিলিয়ে '
              'আবার চেষ্টা করুন।'
        : reply.offline
        ? reply.problem('')
        : 'কুরিয়ারের তথ্য আনা যায়নি। একটু পর আবার চেষ্টা করুন।';
  }
}
