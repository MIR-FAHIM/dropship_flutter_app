import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/potential_person.dart';

/// A search box in a sheet: asks the server a moment after the last letter.
class PotentialSearchController<T> extends GetxController {
  PotentialSearchController(this._find);

  static const minLetters = 2;

  final Future<List<T>> Function(String text) _find;
  final text = TextEditingController();

  /// Null until something was searched.
  final results = Rxn<List<T>>();
  final isSearching = false.obs;
  final searchError = RxnString();

  Timer? _wait;
  String _last = '';

  @override
  void onInit() {
    super.onInit();
    text.addListener(_typed);
  }

  @override
  void onClose() {
    _wait?.cancel();
    text.dispose();
    super.onClose();
  }

  /// Runs when the shown list changes.
  void onNewResults() {}

  void _typed() {
    final words = text.text.trim();
    if (words == _last) return; // only the cursor moved
    _last = words;
    _wait?.cancel();
    if (words.length < minLetters) {
      isSearching.value = false;
      searchError.value = null;
      results.value = null;
      onNewResults();
      return;
    }
    isSearching.value = true;
    _wait = Timer(const Duration(milliseconds: 400), () => _run(words));
  }

  Future<void> _run(String words) async {
    List<T> found = const [];
    String? error;
    try {
      found = await _find(words);
    } catch (_) {
      error = 'Could not search. Try again.';
    }
    if (isClosed || words != _last) return; // closed, or typed on
    searchError.value = error;
    results.value = found;
    isSearching.value = false;
    onNewResults();
  }
}

/// The "Invite to a campaign" sheet: one product is picked.
class CampaignInviteController
    extends PotentialSearchController<PotentialProduct> {
  CampaignInviteController(super.find);

  final picked = Rxn<PotentialProduct>();
  final isSending = false.obs;
  final sendError = RxnString();

  /// Never send a product that is no longer on the screen.
  @override
  void onNewResults() => picked.value = null;
}

/// A sheet with one text (a note or a message) and a save button.
class PotentialTextController extends GetxController {
  PotentialTextController(String start, this.maxLength)
    : text = TextEditingController(text: start);

  final TextEditingController text;

  /// Counted like the server does. Flutter's own counter sees a Bangla letter
  /// with its signs as one, so it would let too long texts through.
  final int maxLength;
  final length = 0.obs;
  final isSaving = false.obs;
  final error = RxnString();

  bool get isTooLong => length.value > maxLength;

  @override
  void onInit() {
    super.onInit();
    void count() => length.value = text.text.trim().runes.length;
    text.addListener(count);
    count();
  }

  @override
  void onClose() {
    text.dispose();
    super.onClose();
  }
}
