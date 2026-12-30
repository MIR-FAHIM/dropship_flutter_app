import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../model/take_care_questions.dart';

/// Boxes for page links: at least one, at most ten.
class LinkFields {
  final fields = <TextEditingController>[TextEditingController()].obs;

  List<String> get links =>
      TakeCareQuestions.cleanLinks([for (final field in fields) field.text]);

  bool get canAdd => fields.length < TakeCareQuestions.maxLinks;

  set links(List<String> links) => fields.value = [
    for (final link in links.isEmpty ? const [''] : links)
      TextEditingController(text: link),
  ];

  void add() {
    if (canAdd) fields.add(TextEditingController());
  }

  void remove(TextEditingController field) => fields.remove(field);
}
