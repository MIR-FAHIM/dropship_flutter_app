import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart' show showLeadSnack;
import '../../wa_template_admin/view/wa_template_send_sheet.dart';
import '../controller/login_help_controller.dart';
import '../model/login_help_model.dart';
import 'reset_password_sheet.dart';

const _cardBg = Color(0xFF101725);
const _border = Color(0xFF1E293B);
const _waGreen = Color(0xFF128C4A);

/// {name|ভাই} and {admin_name} are filled in by the server. Keep it the same
/// as HELP_MESSAGE in the web's LoginHelpTab.jsx.
const loginHelpMessage = '''
আসসালামু আলাইকুম {name|ভাই}!

আমরা দেখলাম আপনি ResellerBrain-এ লগইন করার চেষ্টা করেছেন, কিন্তু পাসওয়ার্ড না মেলায় লগইন হয়নি।

আমরা কি আপনাকে সাহায্য করব, নাকি আপনার পাসওয়ার্ড রিসেট করে দেব?

নিজে রিসেট করতে চাইলে এই লিংকে যান:
👉 https://resellerbrain.com/forgot-password

ধন্যবাদ,
{admin_name}, ResellerBrain Team''';

/// "28 Dec, 3:05 PM" in Bangladesh time, whatever the phone's own clock says.
String dhakaTime(DateTime? value) {
  if (value == null) return '—';
  final d = value.toUtc().add(const Duration(hours: 6));
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${months[d.month - 1]}, $hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
}

/// People who typed a wrong password and have not signed in since. They leave
/// the list by themselves when they sign in.
class LoginHelpView extends GetView<LoginHelpController> {
  const LoginHelpView({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundColor,
      child: RefreshIndicator(
        onRefresh: controller.load,
        color: AppColors.primaryColor,
        backgroundColor: _cardBg,
        child: Obx(() {
          final rows = controller.visible;
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Header(controller: controller)),
              if (rows.isEmpty)
                SliverToBoxAdapter(child: _Empty(controller: controller))
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  sliver: SliverList.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) => _PersonCard(
                      person: rows[i],
                      onReset: () => _reset(context, rows[i]),
                      onWhatsApp: () => _message(context, rows[i]),
                    ),
                  ),
                ),
              if (controller.total.value > controller.people.length)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'Showing the latest ${controller.people.length} of ${controller.total.value}. Choose a shorter period to see fewer.',
                      style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12.5),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _reset(BuildContext context, LoginHelpPerson person) async {
    if (await showResetPasswordSheet(context, controller, person)) {
      showLeadSnack('পাসওয়ার্ড রিসেট হয়েছে');
    }
  }

  Future<void> _message(BuildContext context, LoginHelpPerson person) async {
    await showWaTemplateSendSheet(
      context,
      targetType: 'user',
      targetId: person.userId,
      phone: person.phone,
      name: person.name,
      defaultBody: loginHelpMessage,
    );
    await controller.load(); // shows "Messaged" when it was sent or copied
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final LoginHelpController controller;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.homeTextColor3;
    return Obx(() {
      final total = controller.total.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$total ${total == 1 ? 'person' : 'people'} could not log in',
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${controller.notMessaged.value} not messaged yet. They leave this list by themselves when they log in.',
              style: TextStyle(color: muted, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.searchController,
              style: TextStyle(color: AppColors.homeTextColor1, fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: _cardBg,
                hintText: 'Name, phone, email or ID',
                hintStyle: TextStyle(color: muted, fontSize: 13.5),
                prefixIcon: Icon(Icons.search_rounded, color: muted, size: 20),
                suffixIcon: controller.search.value.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        onPressed: controller.searchController.clear,
                        icon: Icon(Icons.close_rounded, color: muted, size: 18),
                      ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primaryColor),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final f in LoginHelpFilter.values)
                  ChoiceChip(
                    label: Text(f.label),
                    selected: controller.filter.value == f,
                    onSelected: (_) => controller.filter.value = f,
                    showCheckmark: false,
                    backgroundColor: _cardBg,
                    selectedColor: AppColors.primaryColor,
                    side: const BorderSide(color: _border),
                    labelStyle: TextStyle(
                      color: controller.filter.value == f
                          ? AppColors.textColorBlack
                          : AppColors.homeTextColor2,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                DropdownButton<int>(
                  value: controller.days.value,
                  dropdownColor: _cardBg,
                  underline: const SizedBox.shrink(),
                  iconEnabledColor: muted,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 13.5,
                  ),
                  items: [
                    for (final p in LoginHelpController.periods.entries)
                      DropdownMenuItem(value: p.key, child: Text(p.value)),
                  ],
                  onChanged: (v) => controller.setDays(v ?? 30),
                ),
                const Spacer(),
                if (controller.isLoading.value && controller.people.isNotEmpty)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryColor,
                    ),
                  ),
              ],
            ),
            if (controller.errorMessage.value != null &&
                controller.people.isNotEmpty)
              Text(
                'Could not refresh: ${controller.errorMessage.value}',
                style: TextStyle(color: AppColors.redTextColor, fontSize: 12.5),
              ),
          ],
        ),
      );
    });
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.controller});

  final LoginHelpController controller;

  @override
  Widget build(BuildContext context) {
    final noData = controller.people.isEmpty;
    final error = controller.errorMessage.value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        children: [
          if (noData && controller.isLoading.value)
            CircularProgressIndicator(color: AppColors.primaryColor)
          else ...[
            Icon(
              noData && error != null
                  ? Icons.cloud_off_rounded
                  : Icons.how_to_reg_rounded,
              size: 40,
              color: noData && error != null
                  ? AppColors.redTextColor
                  : AppColors.primaryColor,
            ),
            const SizedBox(height: 12),
            Text(
              !noData
                  ? 'Nobody matches this filter.'
                  : error ?? 'Nobody is stuck at login right now.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.homeTextColor2, fontSize: 14),
            ),
            if (noData && error != null)
              TextButton(
                onPressed: controller.load,
                child: const Text('Try again'),
              ),
          ],
        ],
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.person,
    required this.onReset,
    required this.onWhatsApp,
  });

  final LoginHelpPerson person;
  final VoidCallback onReset;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.homeTextColor3;
    final p = person;

    Widget badge(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11.5)),
    );

    Widget line(IconData icon, String text, Color color) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: TextStyle(color: color, fontSize: 13)),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                p.displayName,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              badge(p.typeLabel, AppColors.homeTextColor3),
              if (!p.isActive) badge('Account not active', AppColors.golden),
            ],
          ),
          const SizedBox(height: 4),
          SelectableText(
            p.contact.isEmpty ? 'No phone or email' : p.contact,
            style: TextStyle(color: muted, fontSize: 13),
          ),
          line(
            Icons.lock_outline_rounded,
            '${p.attempts} wrong ${p.attempts == 1 ? 'try' : 'tries'} · last ${dhakaTime(p.lastFailedAt)}',
            AppColors.redTextColor,
          ),
          if (p.isMessaged)
            line(
              Icons.check_rounded,
              'Messaged ${dhakaTime(p.messagedAt)}${p.messagedBy.isEmpty ? '' : ', ${p.messagedBy}'}',
              AppColors.greenTextColor,
            )
          else
            line(Icons.schedule_rounded, 'Not messaged yet', muted),
          if (p.passwordResetAt != null)
            line(
              Icons.key_rounded,
              'Password changed ${dhakaTime(p.passwordResetAt)}',
              AppColors.accentBlue,
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (p.isDropshipper) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.homeTextColor1,
                      side: const BorderSide(color: Color(0xFF334155)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: onReset,
                    icon: const Icon(Icons.key_rounded, size: 17),
                    label: const Text('Password'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _waGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF1E293B),
                    disabledForegroundColor: muted,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: p.phone.isEmpty ? null : onWhatsApp,
                  icon: const Icon(Icons.chat_rounded, size: 17),
                  label: Text(p.phone.isEmpty ? 'No phone' : 'WhatsApp'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
