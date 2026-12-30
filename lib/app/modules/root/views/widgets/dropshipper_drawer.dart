import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../controller/root_dropshipper_controller.dart';
import '../../model/dropshipper_menu.dart';

/// The website's sidebar: account on top, all pages in 4 groups.
class DropshipperDrawer extends GetView<RootDropshipperController> {
  const DropshipperDrawer({super.key});

  void _open(BuildContext context, String path) {
    Navigator.pop(context);
    controller.open(path);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0E1521),
      child: SafeArea(
        child: Obx(() {
          final path = controller.path.value;
          final bangla = controller.inBangla.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: DropshipperAccountTile(
                  onTap: () => _open(context, DropshipperPaths.account),
                ),
              ),
              Divider(height: 1, color: AppColors.dividerColor),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                  children: [
                    for (final section in dropshipperMenu) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                        child: Text(
                          section.title.toUpperCase(),
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      for (final item in section.items)
                        if (item.children.isEmpty)
                          _MenuTile(
                            item,
                            bangla: bangla,
                            active: item.path == path,
                            onTap: () => _open(context, item.path),
                          )
                        else
                          _MenuGroup(
                            item,
                            bangla: bangla,
                            path: path,
                            onOpen: (target) => _open(context, target),
                          ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
              Divider(height: 1, color: AppColors.dividerColor),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: DropshipperSocialRow(),
              ),
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.logout_rounded,
                  color: AppColors.redTextColor,
                  size: 20,
                ),
                title: Text(
                  bangla ? 'লগ আউট' : 'Logout',
                  style: TextStyle(
                    color: AppColors.redTextColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  controller.logout();
                },
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Initials, name and phone.
class DropshipperAccountTile extends GetView<RootDropshipperController> {
  const DropshipperAccountTile({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Material(
        color: const Color(0xFF101725),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF1E293B)),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: AppColors.primarydeepLightColor,
            child: Text(
              controller.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          title: Text(
            controller.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            controller.phone.isEmpty ? 'Account' : controller.phone,
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
          ),
          trailing: onTap == null
              ? null
              : Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.homeTextColor3,
                ),
        ),
      ),
    );
  }
}

/// WhatsApp, Facebook and YouTube of ResellerBrain.
class DropshipperSocialRow extends StatelessWidget {
  const DropshipperSocialRow({super.key});

  @override
  Widget build(BuildContext context) {
    Widget button(String label, IconData icon, Color color, VoidCallback go) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: IconButton.filled(
            tooltip: label,
            onPressed: go,
            style: IconButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            ),
            icon: Icon(icon, size: 19),
          ),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        button(
          'WhatsApp-এ কথা বলুন',
          Icons.chat_rounded,
          const Color(0xFF25D366),
          () => SiteLinks.openWhatsApp(
            'হাই ResellerBrain, আমার একটি প্রশ্ন ছিল।',
          ),
        ),
        button(
          'Facebook পেজ',
          Icons.facebook_rounded,
          const Color(0xFF1877F2),
          () => SiteLinks.open(Uri.parse(SiteLinks.facebook)),
        ),
        button(
          'YouTube চ্যানেল',
          Icons.play_arrow_rounded,
          const Color(0xFFE00000),
          () => SiteLinks.open(Uri.parse(SiteLinks.youtube)),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile(
    this.item, {
    required this.bangla,
    required this.active,
    required this.onTap,
  });

  final DropshipperMenuItem item;
  final bool bangla;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primaryColor : AppColors.homeTextColor2;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      selected: active,
      selectedTileColor: AppColors.primaryColor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: Icon(item.icon, size: 20, color: color),
      title: Text(
        item.title(bangla),
        style: TextStyle(
          color: color,
          fontSize: 13.5,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup(
    this.item, {
    required this.bangla,
    required this.path,
    required this.onOpen,
  });

  final DropshipperMenuItem item;
  final bool bangla;
  final String path;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final active = item.children.any((child) => child.path == path);
    final color = active ? AppColors.primaryColor : AppColors.homeTextColor2;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        initiallyExpanded: active,
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.only(left: 18),
        iconColor: AppColors.homeTextColor2,
        collapsedIconColor: AppColors.homeTextColor3,
        leading: Icon(item.icon, size: 20, color: color),
        title: Text(
          item.title(bangla),
          style: TextStyle(
            color: color,
            fontSize: 13.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        children: [
          for (final child in item.children)
            _MenuTile(
              child,
              bangla: bangla,
              active: child.path == path,
              onTap: () => onOpen(child.path),
            ),
        ],
      ),
    );
  }
}
