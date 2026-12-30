import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../common/bangla.dart';
import '../../common/photo_picker.dart';
import '../model/sourcing_request.dart';
import '../repository/sourcing_repository.dart';
import 'sourcing_controller.dart';

/// The form that asks our team to find a product.
class SourcingFormController extends GetxController {
  SourcingFormController(this._repository, this.list, this._picker);

  final SourcingRepository _repository;
  final SourcingController list;
  final PhotoPicker _picker;

  static const _maxPhoto = 5 * 1024 * 1024;

  final nameField = TextEditingController();
  final budgetField = TextEditingController();
  final daysField = TextEditingController();
  final noteField = TextEditingController();
  final platform = ''.obs;
  final campaign = ''.obs;
  final deadline = ''.obs;
  final date = Rxn<DateTime>();
  final photo = Rxn<UploadPicture>();

  /// Field → what is wrong with it.
  final errors = <String, String>{}.obs;
  final sending = false.obs;

  bool get urgent => deadline.value == '2h' || deadline.value == '6h';

  @override
  void onInit() {
    super.onInit();
    _empty();
  }

  @override
  void onClose() {
    for (final field in [nameField, budgetField, daysField, noteField]) {
      field.dispose();
    }
    super.onClose();
  }

  void _empty() {
    for (final field in [nameField, budgetField, noteField]) {
      field.clear();
    }
    daysField.text = '2';
    platform.value = SourcingRequest.platforms.keys.first;
    campaign.value = SourcingRequest.campaigns.keys.first;
    deadline.value = '24h';
    date.value = null;
    photo.value = null;
    errors.clear();
  }

  void chooseDeadline(String chosen) {
    deadline.value = chosen;
    if (chosen == 'date') {
      date.value ??= DateTime.now().add(const Duration(days: 1));
    }
  }

  Future<void> choosePhoto() async {
    final Uint8List? bytes;
    try {
      bytes = await _picker.pick();
    } catch (_) {
      errors['product_image'] = list.t(
        'Could not open the photo.',
        'ছবিটি খোলা যায়নি।',
      );
      return;
    }
    if (isClosed || bytes == null) return;
    final picture = UploadPicture.of(bytes);
    if (picture == null) {
      errors['product_image'] = list.t(
        'Use a JPG, PNG or WEBP photo.',
        'JPG, PNG বা WEBP ছবি দিন।',
      );
    } else if (bytes.length > _maxPhoto) {
      errors['product_image'] = list.t(
        'Photo must be 5 MB or smaller.',
        'ছবির সাইজ ৫ MB এর মধ্যে হতে হবে।',
      );
    } else {
      errors.remove('product_image');
      photo.value = picture;
    }
  }

  Map<String, String> _check() {
    final budget = num.tryParse(_number(budgetField)) ?? 0;
    final days = int.tryParse(_number(daysField)) ?? 0;
    return {
      if (nameField.text.trim().isEmpty)
        'product_name': list.t('Write the product name.', 'পণ্যের নাম লিখুন।'),
      if (photo.value == null)
        'product_image': list.t('Add a product photo.', 'পণ্যের ছবি দিন।'),
      if (budget < 1 || budget > 100000)
        'daily_budget': list.t(
          'Write the daily budget in dollars (1 or more).',
          'দৈনিক বাজেট ডলারে লিখুন (১ বা বেশি)।',
        ),
      if (deadline.value == 'days' && (days < 1 || days > 60))
        'deadline_days': list.t('1 to 60 days.', '১ থেকে ৬০ দিন।'),
    };
  }

  static String _number(TextEditingController field) =>
      latinDigits(field.text).replaceAll(RegExp(r'[,\s$]'), '');

  Map<String, String> get _form {
    final day = date.value;
    final note = noteField.text.trim();
    return {
      'product_name': nameField.text.trim(),
      'campaign_platform': platform.value,
      'daily_budget': _number(budgetField),
      'campaign_status': campaign.value,
      'confirmation_deadline': deadline.value,
      if (deadline.value == 'days') 'deadline_days': _number(daysField),
      if (deadline.value == 'date' && day != null)
        'deadline_date': [
          day.year,
          '${day.month}'.padLeft(2, '0'),
          '${day.day}'.padLeft(2, '0'),
        ].join('-'),
      if (note.isNotEmpty) 'special_note': note,
    };
  }

  Future<void> submit() async {
    if (sending.value) return;
    errors.value = _check();
    if (errors.isNotEmpty) {
      showLeadSnack(
        list.t('Please check the form.', 'ফর্মটি আবার দেখুন।'),
        error: true,
      );
      return;
    }
    sending.value = true;
    final form = _form;
    final before = list.counts['all'];
    final reply = await _repository.submit(form, photo.value!);
    if (isClosed) return;
    final sent = reply.ok || await _arrived(before, form['product_name']!);
    if (isClosed) return;
    sending.value = false;
    if (!sent) {
      errors.value = reply.fieldErrors;
      showLeadSnack(
        reply.fieldErrors.isEmpty
            ? reply.problem(
                list.t('Could not send it.', 'রিকোয়েস্ট পাঠানো যায়নি।'),
              )
            : list.t('Please check the form.', 'ফর্মটি আবার দেখুন।'),
        error: true,
      );
      return;
    }
    list.root.tracker.track('sourcing.submit');
    _empty();
    list.status.value = 'all';
    unawaited(list.requests.load(quiet: true, toTop: false));
    showLeadSnack(
      list.t(
        'Product requirement submitted! The sourcing team has been alerted.',
        'প্রোডাক্ট রিকোয়ারমেন্ট জমা হয়েছে! সোর্সিং টিমকে জানানো হয়েছে।',
      ),
    );
  }

  /// The answer got lost on the way, but the request is on the server: sending
  /// it again would make a second one.
  Future<bool> _arrived(dynamic before, String name) async {
    if (before == null) return false;
    final reply = await _repository.requests(status: 'all', page: 1);
    if (!reply.ok || isClosed) return false;
    final newest = asRows(reply.dataMap['requests']).firstOrNull;
    return newest?['product_name'] == name &&
        asNumber(asMap(reply.dataMap['counts'])['all']) > asNumber(before);
  }
}
