import 'package:flutter/material.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart' show toDhaka;

const potentialCardBg = Color(0xFF101725);
const potentialFieldBg = Color(0xFF090D13);
const potentialBorder = Color(0xFF1E293B);
const potentialWaGreen = Color(0xFF128C4A);

/// "28 Dec" in Bangladesh, whatever the phone's own clock says.
String dhakaDay(DateTime time) => plainDay(toDhaka(time));

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "28 Dec" of a calendar day that has no time zone.
String plainDay(DateTime day) => '${day.day} ${_months[day.month - 1]}';

InputDecoration potentialField(String hint, {Widget? prefix, Widget? suffix}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: potentialFieldBg,
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.homeTextColor3, fontSize: 13.5),
    prefixIcon: prefix,
    suffixIcon: suffix,
    enabledBorder: border(potentialBorder),
    focusedBorder: border(AppColors.primaryColor),
  );
}

/// A dark dropdown that fills its width. [options]: value → label.
class PotentialDropdown extends StatelessWidget {
  const PotentialDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  /// Read out by screen readers.
  final String label;
  final String value;
  final Map<String, String> options;

  /// Null while it can't be changed.
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        height: 44,
        padding: const EdgeInsets.only(left: 12, right: 6),
        decoration: BoxDecoration(
          color: potentialFieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: potentialBorder),
        ),
        child: DropdownButton<String>(
          value: options.containsKey(value) ? value : null,
          isExpanded: true,
          dropdownColor: potentialCardBg,
          underline: const SizedBox.shrink(),
          iconEnabledColor: AppColors.homeTextColor3,
          style: TextStyle(color: AppColors.homeTextColor1, fontSize: 13),
          items: [
            for (final MapEntry(:key, value: text) in options.entries)
              DropdownMenuItem(
                value: key,
                child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (picked) {
                  if (picked != null && picked != value) onChanged!(picked);
                },
        ),
      ),
    );
  }
}
