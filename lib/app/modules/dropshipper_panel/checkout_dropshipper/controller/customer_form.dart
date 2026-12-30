import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../login/models/login_identifier.dart';
import '../../common/bangla.dart';
import '../model/order_math.dart';
import '../repository/checkout_dropshipper_repository.dart';

typedef Area = ({int id, String name});

/// One of the three lists of the delivery place.
class AreaList {
  final items = <Area>[].obs;
  final chosen = Rxn<Area>();
  final loading = false.obs;
  final failed = false.obs;

  /// Which request is the newest, so a late answer is dropped.
  int _turn = 0;

  String get name => chosen.value?.name ?? '';

  void clear() {
    _turn++;
    items.clear();
    chosen.value = null;
    loading.value = false;
    failed.value = false;
  }

  Future<void> load(Future<ApiReply> Function() request) async {
    final turn = ++_turn;
    loading.value = true;
    failed.value = false;
    final reply = await request();
    if (turn != _turn) return;
    loading.value = false;
    failed.value = !reply.ok;
    items.value = [
      for (final row in asRows(reply.data))
        (id: asNumber(row['id']).toInt(), name: '${row['name'] ?? ''}'),
    ];
  }
}

/// Who gets the parcel, where, and what the delivery costs. Used by the quick
/// order and by the checkout of the cart.
class CustomerForm {
  CustomerForm(this._repository, this._shopDistrictId);

  final CheckoutDropshipperRepository _repository;

  /// Where the parcel starts. Null when the API does not say.
  final int? Function() _shopDistrictId;

  final nameField = TextEditingController();
  final phoneField = TextEditingController();
  final addressField = TextEditingController();
  final noteField = TextEditingController();

  final division = AreaList();
  final district = AreaList();
  final thana = AreaList();

  final charge = Rxn<num>();
  final zone = ''.obs;
  final charging = false.obs;
  final chargeFailed = false.obs;
  int _chargeTurn = 0;

  String get name => nameField.text.trim();
  String get note => noteField.text.trim();
  String get address =>
      fullAddress(addressField.text, thana.name, district.name);

  /// 01XXXXXXXXX, or null when it is not a mobile number.
  String? get phone {
    final parsed = LoginIdentifier.parse(phoneField.text);
    return parsed?.key == 'phone' ? parsed!.value : null;
  }

  Future<void> loadDivisions() async {
    if (division.items.isEmpty && !division.loading.value) {
      await division.load(_repository.divisions);
    }
  }

  void chooseDivision(Area area) {
    if (division.chosen.value == area) return;
    division.chosen.value = area;
    thana.clear();
    district.clear();
    _clearCharge();
    unawaited(loadDistricts());
  }

  Future<void> loadDistricts() =>
      district.load(() => _repository.districts(division.chosen.value!.id));

  void chooseDistrict(Area area) {
    if (district.chosen.value == area) return;
    district.chosen.value = area;
    thana.clear();
    unawaited(loadThanas());
    unawaited(loadCharge());
  }

  Future<void> loadThanas() =>
      thana.load(() => _repository.thanas(district.chosen.value!.id));

  void chooseThana(Area area) => thana.chosen.value = area;

  void _clearCharge() {
    _chargeTurn++;
    charge.value = null;
    zone.value = '';
    charging.value = false;
    chargeFailed.value = false;
  }

  Future<void> loadCharge() async {
    final to = district.chosen.value;
    final within = division.chosen.value;
    if (to == null || within == null) return;
    _clearCharge();
    final turn = _chargeTurn;
    charging.value = true;
    final reply = await _repository.deliveryCharge(
      divisionId: within.id,
      districtId: to.id,
      fromDistrictId: _shopDistrictId(),
    );
    if (turn != _chargeTurn) return;
    charging.value = false;
    final amount = asNumber(reply.dataMap['charge']);
    chargeFailed.value = !reply.ok || amount <= 0;
    if (chargeFailed.value) return;
    charge.value = amount;
    zone.value = '${reply.dataMap['zone'] ?? ''}';
  }

  /// What is missing, in the order of the form, or null.
  String? get problem {
    if (name.isEmpty) return 'কাস্টমারের পুরো নাম লিখুন';
    if (phone == null) {
      return 'সঠিক ১১ ডিজিটের মোবাইল নম্বর দিন (যেমন: 017XXXXXXXX)';
    }
    if (division.chosen.value == null) return 'বিভাগ নির্বাচন করুন';
    if (district.chosen.value == null) return 'জেলা নির্বাচন করুন';
    if (thana.chosen.value == null) return 'থানা / উপজেলা নির্বাচন করুন';
    if (addressField.text.trim().length < 5) {
      return 'কাস্টমারের বিস্তারিত ডেলিভারি ঠিকানা লিখুন (কমপক্ষে ৫ অক্ষর)';
    }
    if (charging.value) return 'ডেলিভারি চার্জ হিসাব হচ্ছে, একটু অপেক্ষা করুন';
    if (charge.value == null) {
      return 'ডেলিভারি চার্জ হিসাব করা যায়নি। আবার চেষ্টা করুন।';
    }
    return null;
  }

  /// The customer's part of the order request.
  Map<String, dynamic> get body => {
    'customer_name': name,
    'customer_phone': phone,
    'shipping_address': address,
    'division': division.name,
    'district': district.name,
    'area': thana.name,
    'thana': thana.name,
    'zone': zone.value,
    'delivery_charge': charge.value,
  };

  /// Empty for the next customer; the list of divisions stays.
  void clear() {
    for (final field in [nameField, phoneField, addressField, noteField]) {
      field.clear();
    }
    division.chosen.value = null;
    district.clear();
    thana.clear();
    _clearCharge();
  }

  void dispose() {
    clear();
    for (final field in [nameField, phoneField, addressField, noteField]) {
      field.dispose();
    }
  }
}
