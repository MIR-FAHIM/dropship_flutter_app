import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../common/Color.dart';
import '../controller/profile_admin_controller.dart';
import '../model/profile_admin_model.dart';

class ProfileAdminView extends GetView<ProfileAdminController> {
  const ProfileAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          // Ambient tech grid pattern
          Positioned.fill(
            child: CustomPaint(painter: _DarkAmbientGridPainter()),
          ),

          // Top-right ambient radial glow (Teal)
          Positioned(
            top: -60,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryColor.withValues(alpha: 0.12),
                      AppColors.primaryColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom-left ambient radial glow (Violet)
          Positioned(
            bottom: -60,
            left: -60,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.accentViolet.withValues(alpha: 0.08),
                      AppColors.accentViolet.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main Reactive Content
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.profile.value == null) {
                return const _ProfileSkeleton();
              }

              final error = controller.errorMessage.value;
              if (error != null && controller.profile.value == null) {
                return _ProfileErrorState(
                  message: error,
                  onRetry: controller.fetchProfile,
                );
              }

              final profile = controller.profile.value;
              if (profile == null) {
                return _ProfileErrorState(
                  message: 'No profile information available.'.tr,
                  onRetry: controller.fetchProfile,
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchProfile,
                color: AppColors.primaryColor,
                backgroundColor: AppColors.secondbackgroundColor,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  children: [
                    // Profile Header Card
                    _ProfileHeroHeader(
                      profile: profile,
                      onRefresh: controller.fetchProfile,
                      onLogout: () => _confirmSignOut(context),
                    ),

                    const SizedBox(height: 16),

                    // Quick Insights Metric Row
                    _ProfileQuickMetrics(profile: profile),

                    const SizedBox(height: 20),

                    // Section 1: Identity & Credentials
                    _SectionHeader(
                      title: 'Identity & Access'.tr,
                      icon: Icons.badge_rounded,
                      accentColor: AppColors.primaryColor,
                    ),
                    const SizedBox(height: 10),
                    _IdentitySectionCard(profile: profile),

                    const SizedBox(height: 20),

                    // Section 2: Contact Information
                    _SectionHeader(
                      title: 'Contact Information'.tr,
                      icon: CupertinoIcons.location_fill,
                      accentColor: AppColors.accentBlue,
                    ),
                    const SizedBox(height: 10),
                    _ContactSectionCard(profile: profile),

                    const SizedBox(height: 20),

                    // Section 3: Session & Security Actions
                    _SectionHeader(
                      title: 'Session & Management'.tr,
                      icon: CupertinoIcons.shield_fill,
                      accentColor: AppColors.accentViolet,
                    ),
                    const SizedBox(height: 10),
                    _SecuritySectionCard(
                      profile: profile,
                      onRefresh: controller.fetchProfile,
                      onLogout: () => _confirmSignOut(context),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF101725),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.homeTextColor3.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.redTextColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.redTextColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  Icons.logout_rounded,
                  color: AppColors.redTextColor,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Sign Out of Admin Portal'.tr,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to end your active session? You will need to log in again to access the admin controls.'
                    .tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.homeTextColor2,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text('Cancel'.tr),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.logout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.redColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Sign Out'.tr,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

// ---------------------------------------------------------------------------
// Profile Hero Header Card
// ---------------------------------------------------------------------------
class _ProfileHeroHeader extends StatelessWidget {
  const _ProfileHeroHeader({
    required this.profile,
    required this.onRefresh,
    required this.onLogout,
  });

  final ProfileAdminModel profile;
  final Future<void> Function() onRefresh;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final name = _display(profile.name, 'Admin User');
    final email = _display(profile.email, 'No email configured');
    final role = _display(profile.role, 'Administrator');
    final isBanned = _isBanned(profile);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF131C2A), Color(0xFF0F1722)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar Squircle with glowing border and status dot
              Stack(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1B2738), Color(0xFF101926)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.6),
                        width: 1.6,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.2),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        name.characters.first.toUpperCase(),
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: isBanned
                            ? AppColors.redTextColor
                            : AppColors.greenTextColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF131C2A),
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (isBanned
                                        ? AppColors.redTextColor
                                        : AppColors.greenTextColor)
                                    .withValues(alpha: 0.8),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 16),

              // Name, Email and Badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email,
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        // Role Pill
                        _StatusPill(
                          text: role,
                          icon: Icons.shield_rounded,
                          color: AppColors.primaryColor,
                        ),
                        // Status Pill
                        _StatusPill(
                          text: isBanned ? 'Banned'.tr : 'Active'.tr,
                          icon: isBanned
                              ? Icons.cancel_rounded
                              : Icons.verified_rounded,
                          color: isBanned
                              ? AppColors.redTextColor
                              : AppColors.greenTextColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: Colors.white.withValues(alpha: 0.07), height: 1),
          const SizedBox(height: 12),

          // ID and Action Buttons Row
          Row(
            children: [
              // User ID Chip
              InkWell(
                onTap: () => _copy(context, '${profile.id}', 'Admin ID'),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C131D),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tag_rounded,
                        size: 13,
                        color: AppColors.primaryLightColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'ID: ${_display(profile.id)}',
                        style: TextStyle(
                          color: AppColors.homeTextColor2,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.copy_rounded,
                        size: 12,
                        color: AppColors.homeTextColor3,
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Copy All Info Button
              _HeaderIconButton(
                icon: Icons.content_copy_rounded,
                tooltip: 'Copy all profile data'.tr,
                onTap: () => _copyFullProfile(context, profile),
              ),

              const SizedBox(width: 8),

              // Refresh Button
              _HeaderIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh profile'.tr,
                onTap: onRefresh,
              ),

              const SizedBox(width: 8),

              // Logout Button
              _HeaderIconButton(
                icon: Icons.logout_rounded,
                tooltip: 'Sign out'.tr,
                iconColor: AppColors.redTextColor,
                onTap: onLogout,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick Metrics Row (3-column insight cards)
// ---------------------------------------------------------------------------
class _ProfileQuickMetrics extends StatelessWidget {
  const _ProfileQuickMetrics({required this.profile});

  final ProfileAdminModel profile;

  @override
  Widget build(BuildContext context) {
    final isBanned = _isBanned(profile);
    final userType = _display(profile.userType, 'Admin');
    final role = _display(profile.role, 'Staff');

    return Row(
      children: [
        Expanded(
          child: _MetricTile(
            label: 'Access'.tr,
            value: userType,
            icon: Icons.admin_panel_settings_rounded,
            accentColor: AppColors.primaryColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricTile(
            label: 'Role'.tr,
            value: role,
            icon: Icons.workspace_premium_rounded,
            accentColor: AppColors.accentBlue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricTile(
            label: 'Status'.tr,
            value: isBanned ? 'Restricted'.tr : 'Verified'.tr,
            icon: isBanned
                ? Icons.warning_amber_rounded
                : Icons.check_circle_rounded,
            accentColor: isBanned
                ? AppColors.redTextColor
                : AppColors.greenTextColor,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accentColor),
              const Spacer(),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 1: Identity & Credentials Card
// ---------------------------------------------------------------------------
class _IdentitySectionCard extends StatelessWidget {
  const _IdentitySectionCard({required this.profile});

  final ProfileAdminModel profile;

  @override
  Widget build(BuildContext context) {
    final isBanned = _isBanned(profile);

    return _GlassCard(
      child: Column(
        children: [
          _InteractiveRow(
            label: 'User ID'.tr,
            value: _display(profile.id),
            icon: CupertinoIcons.number,
            canCopy: true,
          ),
          const _RowDivider(),
          _InteractiveRow(
            label: 'Full Name'.tr,
            value: _display(profile.name),
            icon: CupertinoIcons.person_fill,
            canCopy: true,
          ),
          const _RowDivider(),
          _InteractiveRow(
            label: 'User Type'.tr,
            value: _display(profile.userType),
            icon: CupertinoIcons.person_2_fill,
            canCopy: true,
          ),
          const _RowDivider(),
          _InteractiveRow(
            label: 'Assigned Role'.tr,
            value: _display(profile.role),
            icon: CupertinoIcons.shield_fill,
            canCopy: true,
          ),
          const _RowDivider(),
          _InteractiveRow(
            label: 'Account Status'.tr,
            value: isBanned ? 'Banned'.tr : 'Active'.tr,
            icon: isBanned
                ? CupertinoIcons.clear_circled_solid
                : CupertinoIcons.check_mark_circled_solid,
            valueColor: isBanned
                ? AppColors.redTextColor
                : AppColors.greenTextColor,
            customTrailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color:
                    (isBanned
                            ? AppColors.redTextColor
                            : AppColors.greenTextColor)
                        .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color:
                      (isBanned
                              ? AppColors.redTextColor
                              : AppColors.greenTextColor)
                          .withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                isBanned ? 'RESTRICTED'.tr : 'OPERATIONAL'.tr,
                style: TextStyle(
                  color: isBanned
                      ? AppColors.redTextColor
                      : AppColors.greenTextColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 2: Contact Information Card
// ---------------------------------------------------------------------------
class _ContactSectionCard extends StatelessWidget {
  const _ContactSectionCard({required this.profile});

  final ProfileAdminModel profile;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      child: Column(
        children: [
          _InteractiveRow(
            label: 'Email Address'.tr,
            value: _display(profile.email),
            icon: CupertinoIcons.mail_solid,
            canCopy: true,
          ),
          const _RowDivider(),
          _InteractiveRow(
            label: 'Phone Number'.tr,
            value: _display(profile.phone),
            icon: CupertinoIcons.phone_fill,
            canCopy: true,
          ),
          const _RowDivider(),
          _InteractiveRow(
            label: 'Office / Address'.tr,
            value: _display(profile.address),
            icon: CupertinoIcons.location_solid,
            canCopy: true,
            isMultiline: true,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 3: Session & Security Card
// ---------------------------------------------------------------------------
class _SecuritySectionCard extends StatelessWidget {
  const _SecuritySectionCard({
    required this.profile,
    required this.onRefresh,
    required this.onLogout,
  });

  final ProfileAdminModel profile;
  final Future<void> Function() onRefresh;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      child: Column(
        children: [
          _InteractiveRow(
            label: 'Auth Protocol'.tr,
            value: 'Bearer Token (Encrypted)'.tr,
            icon: CupertinoIcons.lock_shield_fill,
            customTrailing: Icon(
              Icons.verified_rounded,
              color: AppColors.primaryColor,
              size: 20,
            ),
          ),
          const _RowDivider(),
          InkWell(
            onTap: onRefresh,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.sync_rounded,
                      size: 19,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sync Profile Data'.tr,
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Fetch the latest credentials from the server'.tr,
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.homeTextColor3,
                  ),
                ],
              ),
            ),
          ),
          const _RowDivider(),
          InkWell(
            onTap: onLogout,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.redTextColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.logout_rounded,
                      size: 19,
                      color: AppColors.redTextColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Log Out Session'.tr,
                          style: TextStyle(
                            color: AppColors.redTextColor,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Terminate this active admin session safely'.tr,
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.redTextColor.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Reusable UI Components
// ---------------------------------------------------------------------------
class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.07),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: accentColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: AppColors.homeTextColor2,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _InteractiveRow extends StatelessWidget {
  const _InteractiveRow({
    required this.label,
    required this.value,
    required this.icon,
    this.canCopy = false,
    this.isMultiline = false,
    this.valueColor,
    this.customTrailing,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool canCopy;
  final bool isMultiline;
  final Color? valueColor;
  final Widget? customTrailing;

  @override
  Widget build(BuildContext context) {
    final effectiveValueColor = valueColor ?? AppColors.homeTextColor1;

    return InkWell(
      onTap: canCopy ? () => _copy(context, value, label) : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          crossAxisAlignment: isMultiline
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF141E2D),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: AppColors.primaryLightColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      color: effectiveValueColor,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: isMultiline ? 3 : 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (customTrailing != null) ...[
              const SizedBox(width: 10),
              customTrailing!,
            ] else if (canCopy) ...[
              const SizedBox(width: 10),
              Icon(
                Icons.copy_rounded,
                size: 15,
                color: AppColors.homeTextColor3.withValues(alpha: 0.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 64),
      child: Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.text,
    required this.icon,
    required this.color,
  });

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? AppColors.primaryLightColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFF0C131D),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shimmer Skeleton Loading View
// ---------------------------------------------------------------------------
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF101725),
      highlightColor: const Color(0xFF1B283D),
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // Header skeleton card
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          const SizedBox(height: 16),
          // 3 Metric tiles skeleton
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Card 1 skeleton
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 24),
          // Card 2 skeleton
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Error & Empty State View
// ---------------------------------------------------------------------------
class _ProfileErrorState extends StatelessWidget {
  const _ProfileErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF101725),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.redTextColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.redTextColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  CupertinoIcons.exclamationmark_triangle_fill,
                  size: 30,
                  color: AppColors.redTextColor,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Unable to Load Profile'.tr,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primarydeepLightColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onRetry,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 18,
                            color: AppColors.textColorBlack,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Try Again'.tr,
                            style: TextStyle(
                              color: AppColors.textColorBlack,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers & Grid Background Painter
// ---------------------------------------------------------------------------
void _copy(BuildContext context, String text, String label) {
  Clipboard.setData(ClipboardData(text: text));
  Get.rawSnackbar(
    titleText: Text(
      'Copied to Clipboard'.tr,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    ),
    messageText: Text(
      '$label: "$text"',
      style: TextStyle(color: AppColors.homeTextColor2, fontSize: 12),
    ),
    backgroundColor: const Color(0xFF142030),
    borderColor: AppColors.primaryColor.withValues(alpha: 0.35),
    borderWidth: 1.2,
    borderRadius: 14,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    snackPosition: SnackPosition.BOTTOM,
    duration: const Duration(seconds: 2),
    icon: Icon(
      Icons.check_circle_rounded,
      color: AppColors.primaryColor,
      size: 24,
    ),
  );
}

void _copyFullProfile(BuildContext context, ProfileAdminModel profile) {
  final summary =
      '''
Dropship Admin Profile
----------------------
User ID: ${_display(profile.id)}
Name: ${_display(profile.name)}
Email: ${_display(profile.email)}
Phone: ${_display(profile.phone)}
Address: ${_display(profile.address)}
User Type: ${_display(profile.userType)}
Role: ${_display(profile.role)}
Status: ${_isBanned(profile) ? 'Banned' : 'Active'}
''';
  _copy(context, summary.trim(), 'Full Profile Summary');
}

bool _isBanned(ProfileAdminModel profile) {
  return profile.banned == true ||
      profile.banned == 1 ||
      profile.banned?.toString() == '1';
}

String _display(Object? value, [String fallback = 'Not configured']) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty || text == 'null' ? fallback : text;
}

class _DarkAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..strokeWidth = 1.0;

    const double step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
