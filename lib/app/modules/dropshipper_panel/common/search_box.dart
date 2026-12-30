import 'package:flutter/material.dart';

import '../../../common/Color.dart';
import '../../login/views/widgets/auth_widgets.dart';

/// A search field with a button to empty it.
class SearchBox extends StatelessWidget {
  const SearchBox(
    this.field, {
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController field;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: field,
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    style: authInputStyle,
    decoration: authDecoration(
      hint: hint,
      icon: Icons.search_rounded,
      suffix: ListenableBuilder(
        listenable: field,
        builder: (_, _) => field.text.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  field.clear();
                  onChanged('');
                },
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.homeTextColor3,
                ),
              ),
      ),
    ),
  );
}
