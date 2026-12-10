import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/Color.dart';
import '../model/lead_admin_model.dart';

/// Cyber dark-fill pill with vibrant luminous text and glowing border.
class LeadPill extends StatelessWidget {
  const LeadPill({
    super.key,
    required this.label,
    required this.fill,
    required this.text,
    this.onTap,
    this.selected = false,
    this.dense = false,
  });

  factory LeadPill.option(
    LeadOption option, {
    VoidCallback? onTap,
    bool selected = false,
    bool dense = false,
  }) {
    final (darkFill, darkText, darkBorder) = _resolveOptionColors(
      option.value,
      option.fill,
      option.text,
      selected,
    );
    return LeadPill(
      label: option.label,
      fill: darkFill,
      text: darkText,
      onTap: onTap,
      selected: selected,
      dense: dense,
    );
  }

  final String label;
  final Color fill;
  final Color text;
  final VoidCallback? onTap;
  final bool selected;
  final bool dense;

  static (Color, Color, Color) _resolveOptionColors(
    String value,
    Color defaultFill,
    Color defaultText,
    bool isSelected,
  ) {
    Color vibrantColor;
    switch (value) {
      case 'new':
        vibrantColor = const Color(0xFF38BDF8); // Cyan
        break;
      case 'contacted':
        vibrantColor = const Color(0xFFFBBF24); // Amber
        break;
      case 'converted':
        vibrantColor = const Color(0xFF34D399); // Emerald
        break;
      case 'cancelled':
        vibrantColor = const Color(0xFFFB7185); // Rose
        break;
      case 'dropshipper':
        vibrantColor = const Color(0xFF818CF8); // Electric Indigo
        break;
      case 'supplier':
        vibrantColor = const Color(0xFFC084FC); // Neon Purple
        break;
      case 'interested':
        vibrantColor = const Color(0xFF34D399); // Emerald
        break;
      case 'not_interested':
        vibrantColor = const Color(0xFFFB7185); // Rose
        break;
      case 'call_later':
        vibrantColor = const Color(0xFFFBBF24); // Amber
        break;
      case 'messaged':
        vibrantColor = const Color(0xFF38BDF8); // Sky Blue
        break;
      case 'phone_off':
        vibrantColor = const Color(0xFF94A3B8); // Slate
        break;
      case 'no_answer':
        vibrantColor = const Color(0xFFA1A1AA); // Zinc
        break;
      default:
        // If the default fill is bright, adapt it to a luminous dark-surface tint
        if (defaultFill.computeLuminance() > 0.4) {
          vibrantColor = AppColors.primaryColor;
        } else {
          return (
            defaultFill,
            defaultText,
            isSelected ? defaultText : defaultText.withValues(alpha: 0.3),
          );
        }
    }

    final effectiveFill = vibrantColor.withValues(
      alpha: isSelected ? 0.22 : 0.12,
    );
    final effectiveBorder = vibrantColor.withValues(
      alpha: isSelected ? 0.9 : 0.35,
    );
    return (effectiveFill, vibrantColor, effectiveBorder);
  }

  @override
  Widget build(BuildContext context) {
    // Check if the passed fill is overly bright for a dark theme and adapt
    final isBright = fill.computeLuminance() > 0.45;
    final effectiveFill = isBright
        ? (text.computeLuminance() > 0.45
              ? AppColors.primaryColor.withValues(alpha: 0.12)
              : text.withValues(alpha: 0.12))
        : fill;
    final effectiveText = isBright
        ? (text.computeLuminance() > 0.45
              ? AppColors.primaryColor
              : (text == const Color(0xFF1F2937) ||
                        text == const Color(0xFF4B5563)
                    ? AppColors.homeTextColor1
                    : text))
        : text;
    final effectiveBorder = selected
        ? effectiveText
        : effectiveText.withValues(alpha: 0.3);

    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 11,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: effectiveFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: effectiveBorder, width: selected ? 1.5 : 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: effectiveText,
          fontSize: dense ? 10.5 : 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: pill,
    );
  }
}

/// Muted "+ Tag" style pill used where no option is set.
class LeadEmptyPill extends StatelessWidget {
  const LeadEmptyPill({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 13, color: AppColors.primaryColor),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LeadSheetTitle extends StatelessWidget {
  const LeadSheetTitle({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.homeTextColor3.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ],
      ),
    );
  }
}

void showLeadSnack(String message, {bool error = false, bool warning = false}) {
  Get.rawSnackbar(
    messageText: Row(
      children: [
        Icon(
          error
              ? Icons.error_outline_rounded
              : warning
              ? Icons.warning_amber_rounded
              : Icons.check_circle_outline_rounded,
          color: error
              ? AppColors.redTextColor
              : warning
              ? AppColors.golden
              : AppColors.primaryColor,
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    ),
    backgroundColor: error
        ? const Color(0xFF2D151B)
        : warning
        ? const Color(0xFF2C1E0F)
        : const Color(0xFF0F1B2B),
    borderColor: error
        ? AppColors.redTextColor.withValues(alpha: 0.5)
        : warning
        ? AppColors.golden.withValues(alpha: 0.5)
        : AppColors.primaryColor.withValues(alpha: 0.5),
    borderWidth: 1,
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    duration: const Duration(seconds: 3),
    snackPosition: SnackPosition.BOTTOM,
  );
}

// ---- Contact -------------------------------------------------------------

/// Same rule as the web `whatsappUrl`: 01XXXXXXXXX → 8801XXXXXXXXX.
Uri? leadWhatsAppUri(LeadAdminModel lead) => whatsAppUriFor(
  lead.phoneNormalized.isNotEmpty ? lead.phoneNormalized : lead.phone,
);

Uri? whatsAppUriFor(String phone, {String? message}) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  final intl = digits.startsWith('880')
      ? digits
      : digits.startsWith('0')
      ? '88$digits'
      : digits;
  final uri = Uri.https('wa.me', '/$intl');
  return message == null || message.isEmpty
      ? uri
      : uri.replace(queryParameters: {'text': message});
}

Uri? telUriFor(String phone) {
  final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
  return clean.isEmpty ? null : Uri.parse('tel:$clean');
}

Future<void> launchLeadUri(Uri? uri) async {
  if (uri == null) return;
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // fall through
  }
  showLeadSnack('Could not open ${uri.toString()}', error: true);
}

Uri? pageLinkUri(String link) {
  if (link.trim().isEmpty) return null;
  final full = RegExp(r'^https?://', caseSensitive: false).hasMatch(link)
      ? link
      : 'https://$link';
  return Uri.tryParse(full);
}

// ---- Dates (Asia/Dhaka, UTC+6, no DST) -----------------------------------

const _dhakaOffset = Duration(hours: 6);
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Dhaka wall-clock time as a DateTime whose fields read in Dhaka.
DateTime toDhaka(DateTime utc) => utc.toUtc().add(_dhakaOffset);

/// Dhaka wall-clock fields → the UTC instant.
DateTime fromDhaka(int y, int m, int d, [int h = 0, int min = 0]) =>
    DateTime.utc(y, m, d, h, min).subtract(_dhakaOffset);

DateTime dhakaToday() {
  final now = toDhaka(DateTime.now().toUtc());
  return DateTime(now.year, now.month, now.day);
}

/// `17 Nov, 03:47 PM` like the web `formatDateTime`.
String leadDateTime(DateTime? value, {bool withYear = false}) {
  if (value == null) return '';
  final d = toDhaka(value);
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final period = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]}'
      '${withYear ? ' ${d.year}' : ''}, '
      '${hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} $period';
}

String dateParam(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// Next-call presets from the web, as UTC instants.
List<(String, DateTime)> nextCallPresets() {
  final now = DateTime.now().toUtc();
  final today = dhakaToday();
  final tomorrow = today.add(const Duration(days: 1));
  return [
    ('+1 hour', now.add(const Duration(hours: 1))),
    ('+3 hours', now.add(const Duration(hours: 3))),
    ('Today 5:00 PM', fromDhaka(today.year, today.month, today.day, 17)),
    (
      'Tomorrow 11:00 AM',
      fromDhaka(tomorrow.year, tomorrow.month, tomorrow.day, 11),
    ),
    (
      'Tomorrow 4:00 PM',
      fromDhaka(tomorrow.year, tomorrow.month, tomorrow.day, 16),
    ),
  ];
}

/// Date + time pickers in Dhaka wall time; returns the UTC instant.
Future<DateTime?> pickDhakaDateTime(
  BuildContext context,
  DateTime? initial,
) async {
  final start = initial == null ? null : toDhaka(initial);
  final today = dhakaToday();
  final date = await showDatePicker(
    context: context,
    initialDate: start == null
        ? today
        : DateTime(start.year, start.month, start.day),
    firstDate: DateTime(today.year - 1),
    lastDate: DateTime(today.year + 2),
    helpText: 'Next call date',
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: start == null
        ? const TimeOfDay(hour: 11, minute: 0)
        : TimeOfDay(hour: start.hour, minute: start.minute),
    helpText: 'Next call time (Bangladesh)',
  );
  if (time == null) return null;
  return fromDhaka(date.year, date.month, date.day, time.hour, time.minute);
}
