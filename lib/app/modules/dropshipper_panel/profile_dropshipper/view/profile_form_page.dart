import 'package:flutter/material.dart';

import '../../../../common/Color.dart';
import '../../home_dropshipper/view/home_card.dart';

/// The frame of a profile sub-page: title, note, card with fields.
class ProfileFormPage extends StatelessWidget {
  const ProfileFormPage({
    super.key,
    required this.icon,
    required this.title,
    required this.note,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(14),
    child: HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          HomeText(note, size: 12.5, color: AppColors.homeTextColor3),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );
}
