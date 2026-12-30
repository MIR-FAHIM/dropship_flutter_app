import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../common/Color.dart';
import '../../../../../common/site_links.dart';
import '../../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../../root/controller/root_dropshipper_controller.dart';
import '../../../../root/model/dropshipper_menu.dart';
import '../../../common/bangla.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../model/courier_tracking.dart';
import '../../model/dropship_order.dart';

Color orderStatusColor(String status) {
  final text = status.toLowerCase();
  if (RegExp('cancel|return|lost|fail').hasMatch(text)) {
    return AppColors.redTextColor;
  }
  if (RegExp('deliver(ed|y complete)|completed|paid').hasMatch(text)) {
    return AppColors.greenTextColor;
  }
  return text == 'pending' ? AppColors.golden : AppColors.accentBlue;
}

/// A small coloured label.
class OrderTag extends StatelessWidget {
  const OrderTag(this.text, {super.key, required this.color, this.onTap});

  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Color.alphaBlend(
      color.withValues(alpha: 0.14),
      const Color(0xFF101725),
    ),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: onTap == null ? 4 : 7,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            decoration: onTap == null ? null : TextDecoration.underline,
            decorationColor: color,
          ),
        ),
      ),
    ),
  );
}

/// The parcel's number with Copy and Live Track.
class ParcelRow extends StatelessWidget {
  const ParcelRow(this.order, {super.key});

  final DropshipOrder order;

  @override
  Widget build(BuildContext context) {
    final root = Get.find<RootDropshipperController>();
    final id = order.consignment;
    return Row(
      children: [
        Icon(
          Icons.local_shipping_outlined,
          size: 18,
          color: AppColors.accentBlue,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            id,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        CopyButton(
          id,
          tooltip: 'Copy Consignment ID',
          onCopied: () =>
              root.tracker.track('order.copy_consignment', subjectId: order.id),
        ),
        HomeSmallButton(
          'Live Track',
          onTap: () {
            root.tracker.track('order.track_click', subjectId: order.id);
            root.open(DropshipperPaths.trackParcel(id));
          },
        ),
      ],
    );
  }
}

class CopyButton extends StatelessWidget {
  const CopyButton(
    this.text, {
    super.key,
    required this.tooltip,
    this.onCopied,
  });

  final String text;
  final String tooltip;
  final VoidCallback? onCopied;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: () async {
      await Clipboard.setData(ClipboardData(text: text));
      onCopied?.call();
      showLeadSnack('কপি হয়েছে: $text');
    },
    icon: Icon(Icons.copy_rounded, size: 17, color: AppColors.homeTextColor3),
  );
}

/// A phone number that opens the dialler.
class PhoneText extends StatelessWidget {
  const PhoneText(this.phone, {super.key});

  final String phone;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => SiteLinks.open(Uri(scheme: 'tel', path: phone)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(Icons.call_outlined, size: 15, color: AppColors.primaryColor),
          Text(
            phone,
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Steps with a dot each, newest first. More than [first] are folded away.
class StepTimeline extends StatefulWidget {
  const StepTimeline(this.steps, {super.key, this.first = 6});

  final List<TrackingStep> steps;
  final int first;

  @override
  State<StepTimeline> createState() => _StepTimelineState();
}

class _StepTimelineState extends State<StepTimeline> {
  bool _all = false;

  Color _color(StepTone tone) => switch (tone) {
    StepTone.good => AppColors.greenTextColor,
    StepTone.problem => AppColors.redTextColor,
    StepTone.normal => AppColors.accentBlue,
  };

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final shown = _all ? steps : steps.take(widget.first).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, step) in shown.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == 0
                            ? _color(step.tone)
                            : const Color(0xFF475569),
                      ),
                    ),
                    if (index < shown.length - 1)
                      const Expanded(
                        child: VerticalDivider(
                          width: 11,
                          color: Color(0xFF334155),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        HomeText(
                          shortDateTime(step.time),
                          size: 11.5,
                          color: AppColors.homeTextColor3,
                        ),
                        if (step.text.isNotEmpty) HomeText(step.text, size: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (steps.length > widget.first)
          HomeSmallButton(
            _all ? 'Show less' : 'Show all ${steps.length} updates',
            onTap: () => setState(() => _all = !_all),
          ),
      ],
    );
  }
}
