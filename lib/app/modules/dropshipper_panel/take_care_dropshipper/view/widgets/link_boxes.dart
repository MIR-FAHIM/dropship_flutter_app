import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/Color.dart';
import '../../../../login/views/widgets/auth_widgets.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../controller/link_fields.dart';

/// Facebook page links, with a button for one more.
class LinkBoxes extends StatelessWidget {
  const LinkBoxes(
    this.links, {
    super.key,
    this.onChanged,
    this.onAdd,
    this.onRemove,
  });

  final LinkFields links;
  final VoidCallback? onChanged;
  final VoidCallback? onAdd;
  final void Function(TextEditingController field)? onRemove;

  @override
  Widget build(BuildContext context) => Obx(
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final field in links.fields)
          Padding(
            key: ObjectKey(field),
            padding: const EdgeInsets.only(bottom: 8),
            child: TextField(
              controller: field,
              onChanged: (_) => onChanged?.call(),
              keyboardType: TextInputType.url,
              autocorrect: false,
              maxLength: 500,
              style: authInputStyle,
              decoration: authDecoration(
                hint: 'facebook.com/yourpage',
                icon: Icons.link_rounded,
                suffix: links.fields.length < 2
                    ? null
                    : IconButton(
                        tooltip: 'Remove link',
                        onPressed: () => (onRemove ?? links.remove)(field),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 19,
                          color: AppColors.homeTextColor3,
                        ),
                      ),
              ),
            ),
          ),
        if (links.canAdd)
          HomeSmallButton('+ আরেকটি পেজ', onTap: onAdd ?? links.add),
      ],
    ),
  );
}
