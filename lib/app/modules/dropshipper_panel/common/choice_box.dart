import 'package:flutter/material.dart';

import '../../login/views/widgets/auth_widgets.dart';

/// One choice of a list, in the look of the other form fields.
class ChoiceBox<T> extends StatelessWidget {
  const ChoiceBox({
    super.key,
    required this.label,
    required this.value,
    required this.choices,
    required this.onChanged,
    this.isRequired = false,
    this.note,
    this.icon,
    this.hint,
    this.error,
  });

  final String label;

  /// Null shows [hint].
  final T? value;
  final Map<T, String> choices;
  final ValueChanged<T> onChanged;
  final bool isRequired;
  final String? note;
  final IconData? icon;
  final String? hint;
  final String? error;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthLabel(label, isRequired: isRequired, note: note),
        InputDecorator(
          decoration: authDecoration(icon: icon, error: error),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: choices.containsKey(value) ? value : null,
              hint: hint == null
                  ? null
                  : Text(hint!, style: authDecoration().hintStyle),
              isExpanded: true,
              isDense: true,
              menuMaxHeight: 420,
              dropdownColor: const Color(0xFF101725),
              style: authInputStyle,
              items: [
                for (final MapEntry(:key, :value) in choices.entries)
                  DropdownMenuItem(
                    value: key,
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (chosen) {
                if (chosen != null) onChanged(chosen);
              },
            ),
          ),
        ),
      ],
    ),
  );
}
