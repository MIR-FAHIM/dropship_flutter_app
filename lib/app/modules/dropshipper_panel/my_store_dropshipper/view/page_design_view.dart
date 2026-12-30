import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../common/choice_box.dart';
import '../../common/full_screen_form.dart';
import '../../common/panel_sheet.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/page_design_controller.dart';
import '../model/page_design.dart';
import '../model/store_page.dart';

/// Gives the page with its new design, or null when nothing was saved.
Future<StorePage?> openPageDesign(BuildContext context, StorePage page) {
  Get.find<PageDesignController>().start(page);
  return Navigator.of(context).push<StorePage>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const PageDesignView(),
    ),
  );
}

Color _color(dynamic hex) =>
    Color(0xFF000000 | int.parse('$hex'.substring(1), radix: 16));

class PageDesignView extends GetView<PageDesignController> {
  const PageDesignView({super.key});

  Future<void> _save(BuildContext context) async {
    final saved = await controller.save();
    if (saved != null && context.mounted) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) => FullScreenForm(
    title: 'Product Page Design Settings',
    button: Obx(
      () => AuthButton(
        label: 'Save Design',
        icon: Icons.save_rounded,
        loading: controller.saving.value,
        loadingLabel: 'Saving…',
        onTap: () => _save(context),
      ),
    ),
    children: [
      const _Preview(),
      _card('Theme', () => _theme(context)),
      _card('Layout & Hero', _layout),
      _card('Visible Sections', _sections),
      _card('Benefits', _benefits),
      _card('FAQ', _faq),
    ],
  );

  Widget _card(String title, List<Widget> Function() children) => HomeCard(
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [HomeCardTitle(title), ...children()],
      ),
    ),
  );

  List<Widget> _theme(BuildContext context) => [
    const AuthLabel('Choose Theme'),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(key: name, value: label)
            in PageDesign.templates.entries)
          _TemplateBox(
            label,
            PageDesign.ofTemplate(name)['theme'] as Map<String, dynamic>,
            chosen: controller.template.value == name,
            onTap: () => controller.useTemplate(name),
          ),
      ],
    ),
    const SizedBox(height: 6),
    HomeText(
      'থিম বাছাই করলে নিচের সব রং ও লেখা সেই থিমের হয়ে যাবে।',
      size: 12,
      color: AppColors.homeTextColor3,
    ),
    const SizedBox(height: 14),
    ChoiceBox(
      label: 'Font Style',
      value: '${controller.theme['font_style']}',
      choices: PageDesign.fonts,
      onChanged: (value) => controller.theme['font_style'] = value,
    ),
    for (final MapEntry(key: name, value: label) in PageDesign.colors.entries)
      ListTile(
        contentPadding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        title: HomeText(label),
        subtitle: HomeText(
          '${controller.theme[name]}',
          size: 11.5,
          color: AppColors.homeTextColor3,
        ),
        trailing: _Dot(_color(controller.theme[name]), size: 32),
        onTap: () async {
          final chosen = await showPanelSheet<String>(
            context,
            _ColorSheet(label, '${controller.theme[name]}'),
          );
          if (chosen != null) controller.theme[name] = chosen;
        },
      ),
  ];

  List<Widget> _layout() => [
    for (final (label, name, choices) in const [
      ('Layout Style', 'style', PageDesign.styles),
      ('Hero Alignment', 'hero_alignment', PageDesign.alignments),
      ('Image Position', 'image_position', PageDesign.imagePositions),
    ])
      ChoiceBox(
        label: label,
        value: '${controller.layout[name]}',
        choices: choices,
        onChanged: (value) => controller.layout[name] = value,
      ),
    AuthField(
      label: 'Badge Text',
      controller: controller.badgeField,
      maxLength: 80,
    ),
    AuthField(
      label: 'CTA Button Text',
      controller: controller.buttonField,
      maxLength: 50,
    ),
    AuthField(
      label: 'Subtitle',
      controller: controller.subtitleField,
      maxLength: 255,
      maxLines: 3,
    ),
  ];

  List<Widget> _sections() => [
    for (final MapEntry(key: name, value: label) in PageDesign.sections.entries)
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        activeTrackColor: AppColors.primarydeepLightColor,
        value: controller.sections[name] == true,
        onChanged: (value) => controller.sections[name] = value,
        title: HomeText(label),
      ),
  ];

  List<Widget> _benefits() => [
    for (final (index, field) in controller.benefits.indexed)
      Row(
        key: ObjectKey(field),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AuthField(
              label: 'Benefit ${index + 1}',
              controller: field,
              maxLength: 120,
            ),
          ),
          _delete(() => controller.benefits.remove(field)),
        ],
      ),
    _add(
      'Add benefit',
      controller.benefits.length < PageDesign.maxBenefits
          ? controller.addBenefit
          : null,
    ),
  ];

  List<Widget> _faq() => [
    for (final (index, row) in controller.faq.indexed)
      Column(
        key: ObjectKey(row.question),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AuthField(
                  label: 'Question ${index + 1}',
                  controller: row.question,
                  maxLength: 150,
                ),
              ),
              _delete(() => controller.faq.remove(row)),
            ],
          ),
          AuthField(
            label: 'Answer ${index + 1}',
            controller: row.answer,
            maxLength: 300,
            maxLines: 2,
          ),
        ],
      ),
    _add(
      'Add question',
      controller.faq.length < PageDesign.maxFaq ? controller.addFaq : null,
    ),
  ];

  static Widget _delete(VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(top: 26),
    child: IconButton(
      tooltip: 'Delete',
      onPressed: onTap,
      icon: Icon(
        Icons.delete_outline_rounded,
        color: AppColors.redTextColor,
        size: 21,
      ),
    ),
  );

  static Widget _add(String label, VoidCallback? onTap) =>
      AuthOutlineButton(label: label, icon: Icons.add_rounded, onTap: onTap);
}

class _Dot extends StatelessWidget {
  const _Dot(this.color, {this.size = 18, this.chosen = false});

  final Color color;
  final double size;
  final bool chosen;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(
        color: chosen ? AppColors.primaryColor : Colors.white38,
        width: chosen ? 3 : 1,
      ),
    ),
  );
}

class _TemplateBox extends StatelessWidget {
  const _TemplateBox(
    this.label,
    this.theme, {
    required this.chosen,
    required this.onTap,
  });

  final String label;
  final Map<String, dynamic> theme;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: chosen ? const Color(0xFF134E4A) : const Color(0xFF0B111C),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: chosen ? AppColors.primaryColor : const Color(0xFF1E293B),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            HomeText(label, color: AppColors.homeTextColor1),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                for (final name in const [
                  'primary_color',
                  'secondary_color',
                  'background_color',
                  'button_color',
                ])
                  _Dot(_color(theme[name])),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// How the top of the page will look.
class _Preview extends GetView<PageDesignController> {
  const _Preview();

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(() {
      final theme = {...controller.theme};
      final layout = {...controller.layout};
      final center = layout['hero_alignment'] == 'center';
      final text = _color(theme['text_color']);
      final main = _color(theme['primary_color']);
      final title = controller.page.title;
      final align = center ? TextAlign.center : TextAlign.start;
      String or(TextEditingController field, String other) =>
          field.text.trim().isEmpty ? other : field.text;
      return ListenableBuilder(
        listenable: Listenable.merge([
          controller.badgeField,
          controller.buttonField,
          controller.subtitleField,
        ]),
        builder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HomeCardTitle('Preview'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _color(theme['background_color']),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: center
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: main.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: HomeText(
                      or(controller.badgeField, 'Limited Offer'),
                      size: 12,
                      color: main,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title.isEmpty ? 'Product title' : title,
                    textAlign: align,
                    style: TextStyle(
                      color: text,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    or(
                      controller.subtitleField,
                      'Best quality product at the best price',
                    ),
                    textAlign: align,
                    style: TextStyle(
                      color: text.withValues(alpha: 0.75),
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _color(theme['button_color']),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      or(controller.buttonField, 'Order Now'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _color(theme['button_text_color']),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }),
  );
}

/// Common colours, or any colour by its code.
class _ColorSheet extends StatefulWidget {
  const _ColorSheet(this.title, this.now);

  final String title;
  final String now;

  @override
  State<_ColorSheet> createState() => _ColorSheetState();
}

class _ColorSheetState extends State<_ColorSheet> {
  static const _common = [
    '#FFFFFF', '#FFF9F2', '#F0FDFA', '#FAFAF9', '#FFF7ED', '#F1F5F9', //
    '#111827', '#232323', '#334155', '#64748B', '#7C2D12', '#92400E',
    '#DC2626', '#E11D48', '#DB2777', '#9333EA', '#4F46E5', '#2563EB',
    '#0284C7', '#0F766E', '#16A34A', '#65A30D', '#F59E0B', '#E85D3D',
  ];

  late final _code = TextEditingController(text: widget.now);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _code,
    builder: (context, _) {
      final typed = PageDesign.color(latinDigits(_code.text));
      return SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeCardTitle(
              widget.title,
              trailing: typed == null ? null : _Dot(_color(typed), size: 32),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final hex in _common)
                  Semantics(
                    label: hex,
                    button: true,
                    child: InkWell(
                      onTap: () => _code.text = hex,
                      customBorder: const CircleBorder(),
                      child: _Dot(_color(hex), size: 40, chosen: hex == typed),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AuthField(
              label: 'Colour code',
              controller: _code,
              hint: '#E85D3D',
              maxLength: 7,
              textInputAction: TextInputAction.done,
              error: typed == null ? 'Write it like #E85D3D' : null,
            ),
            AuthButton(
              label: 'Use this colour',
              icon: Icons.check_rounded,
              onTap: typed == null ? null : () => Navigator.pop(context, typed),
            ),
          ],
        ),
      );
    },
  );
}
