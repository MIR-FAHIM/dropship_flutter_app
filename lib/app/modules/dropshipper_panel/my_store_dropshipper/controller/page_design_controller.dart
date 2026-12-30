import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../model/page_design.dart';
import '../model/store_page.dart';
import '../repository/my_store_repository.dart';

typedef FaqFields = ({
  TextEditingController question,
  TextEditingController answer,
});

/// How one landing page looks.
class PageDesignController extends GetxController {
  PageDesignController(this._repository);

  final MyStoreRepository _repository;

  late StorePage page;
  final template = 'default'.obs;

  /// colour names and font_style
  final theme = <String, dynamic>{}.obs;
  final layout = <String, dynamic>{}.obs;
  final sections = <String, dynamic>{}.obs;

  final badgeField = TextEditingController();
  final buttonField = TextEditingController();
  final subtitleField = TextEditingController();
  final benefits = <TextEditingController>[].obs;
  final faq = <FaqFields>[].obs;

  final saving = false.obs;

  @override
  void onClose() {
    badgeField.dispose();
    buttonField.dispose();
    subtitleField.dispose();
    // Text boxes of a screen that is closing may still use them.
    super.onClose();
  }

  /// Before the page opens.
  void start(StorePage page) {
    this.page = page;
    saving.value = false;
    template.value = page.template;
    _show(PageDesign.read(page.json['design_settings'], page.template));
  }

  /// A template replaces every setting.
  void useTemplate(String name) {
    template.value = name;
    _show(PageDesign.ofTemplate(name));
  }

  void _show(Map<String, dynamic> design) {
    final hero = asMap(design['hero']);
    theme.value = asMap(design['theme']);
    layout.value = asMap(design['layout']);
    sections.value = asMap(design['sections']);
    badgeField.text = '${hero['badge_text']}';
    buttonField.text = '${hero['cta_text']}';
    subtitleField.text = '${hero['subtitle']}';
    benefits.value = [
      for (final text in design['benefits'] as List)
        TextEditingController(text: '$text'),
    ];
    faq.value = [
      for (final row in asRows(design['faq']))
        (
          question: TextEditingController(text: '${row['question']}'),
          answer: TextEditingController(text: '${row['answer']}'),
        ),
    ];
  }

  void addBenefit() {
    if (benefits.length < PageDesign.maxBenefits) {
      benefits.add(TextEditingController());
    }
  }

  void addFaq() {
    if (faq.length < PageDesign.maxFaq) {
      faq.add((
        question: TextEditingController(),
        answer: TextEditingController(),
      ));
    }
  }

  /// The server takes no code in these texts.
  static String _text(TextEditingController field) =>
      field.text.replaceAll(RegExp('[<>]'), '').trim();

  /// The page with its new design, or null when it did not work.
  Future<StorePage?> save() async {
    if (saving.value) return null;
    saving.value = true;
    final design = {
      'template_id': template.value,
      'design_settings': PageDesign.read({
        'theme': {...theme},
        'layout': {...layout},
        'hero': {
          'badge_text': _text(badgeField),
          'cta_text': _text(buttonField),
          'subtitle': _text(subtitleField),
        },
        'sections': {...sections},
        'benefits': [for (final field in benefits) _text(field)],
        'faq': [
          for (final row in faq)
            {'question': _text(row.question), 'answer': _text(row.answer)},
        ],
      }, template.value),
    };
    final reply = await _repository.saveDesign(page.id, design);
    if (isClosed) return null;
    saving.value = false;
    if (!reply.ok) {
      showLeadSnack(reply.problem('Design save failed'), error: true);
      return null;
    }
    showLeadSnack('Product page design saved');
    return StorePage.fromJson({...page.json, ...design});
  }
}
