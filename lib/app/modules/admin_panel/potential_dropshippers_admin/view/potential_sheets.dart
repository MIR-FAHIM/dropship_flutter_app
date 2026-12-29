import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart' show showLeadSnack;
import '../controller/potential_dropshippers_controller.dart';
import '../controller/potential_sheet_controllers.dart';
import '../model/potential_person.dart';
import '../model/potential_text.dart';
import 'potential_style.dart';

Future<void> _open<C extends GetxController>(
  BuildContext context,
  C controller,
  Widget Function(C controller) builder,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: potentialCardBg,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    side: BorderSide(color: potentialBorder),
  ),
  builder: (_) => GetBuilder<C>(
    init: controller,
    global: false,
    dispose: (state) => state.controller?.onDelete(),
    builder: builder,
  ),
);

/// Invite to a campaign: pick one product for one dropshipper. They see it on
/// their dashboard, get a notification and answer there.
Future<void> showCampaignInviteSheet(
  BuildContext context,
  PotentialDropshippersController page,
  PotentialPerson person,
) => _open(
  context,
  CampaignInviteController(page.findProducts),
  (sheet) => _CampaignSheet(page: page, sheet: sheet, person: person),
);

/// Put any dropshipper on the list, whatever their points are.
Future<void> showAddDropshipperSheet(
  BuildContext context,
  PotentialDropshippersController page,
) => _open(
  context,
  PotentialSearchController<DropshipperToAdd>(page.findDropshippers),
  (sheet) => _AddSheet(page: page, sheet: sheet),
);

/// Invite to Hire Experts. They choose the expert and agree to the price themselves.
Future<void> showMarketingInviteSheet(
  BuildContext context,
  PotentialDropshippersController page,
  PotentialPerson person,
) => _open(
  context,
  PotentialTextController(marketingMessage(person.name), 500),
  (sheet) => _TextSheet(
    sheet: sheet,
    title: 'Invite to professional marketing',
    subtitle:
        '${person.displayName} gets a notification that opens Hire Experts.',
    warning: person.marketingInvitedAt == null
        ? null
        : 'Already invited on ${dhakaDay(person.marketingInvitedAt!)}. This sends it again.',
    help:
        'They choose the expert and agree to the price themselves. Their request then shows here and in Hire Experts jobs.',
    button: 'Send invitation',
    done: '${person.displayName} was invited',
    canBeEmpty: false,
    onSave: (text) => page.inviteToMarketing(person, text),
  ),
);

Future<void> showPotentialNoteSheet(
  BuildContext context,
  PotentialDropshippersController page,
  PotentialPerson person,
) => _open(
  context,
  PotentialTextController(person.note, 2000),
  (sheet) => _TextSheet(
    sheet: sheet,
    title: 'Note about ${person.displayName}',
    subtitle: 'Only the team can see it.',
    button: 'Save note',
    done: 'Saved',
    canBeEmpty: true,
    onSave: (text) => page.save(person.id, {'note': text}),
  ),
);

class _Shell extends StatelessWidget {
  const _Shell({
    required this.title,
    required this.subtitle,
    required this.children,
    this.error,
    this.button,
    this.isBusy = false,
    this.onPressed,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final String? error;
  final String? button;
  final bool isBusy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: (media.size.height - media.viewInsets.bottom) * 0.88,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: AppColors.homeTextColor1,
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.homeTextColor3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...children,
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: AppColors.redTextColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                if (button != null) ...[
                  const SizedBox(height: 14),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: AppColors.textColorBlack,
                      disabledBackgroundColor: potentialBorder,
                      disabledForegroundColor: AppColors.homeTextColor3,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: isBusy ? null : onPressed,
                    child: isBusy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryColor,
                            ),
                          )
                        : Text(button!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.sheet,
    required this.hint,
    this.autofocus = false,
  });

  final PotentialSearchController<Object> sheet;
  final String hint;

  /// Off where the keyboard would cover a list that is already useful.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => Obx(
    () => TextField(
      controller: sheet.text,
      autofocus: autofocus,
      style: TextStyle(color: AppColors.homeTextColor1, fontSize: 14),
      decoration: potentialField(
        hint,
        prefix: Icon(
          Icons.search_rounded,
          color: AppColors.homeTextColor3,
          size: 20,
        ),
        suffix: sheet.isSearching.value
            ? Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryColor,
                  ),
                ),
              )
            : null,
      ),
    ),
  );
}

Widget _message(String text) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 28),
  child: Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(color: AppColors.homeTextColor3, fontSize: 13.5),
  ),
);

class _CampaignSheet extends StatelessWidget {
  const _CampaignSheet({
    required this.page,
    required this.sheet,
    required this.person,
  });

  final PotentialDropshippersController page;
  final CampaignInviteController sheet;
  final PotentialPerson person;

  Future<void> _send(BuildContext context) async {
    final product = sheet.picked.value;
    if (product == null || sheet.isSending.value) return;
    sheet.isSending.value = true;
    sheet.sendError.value = null;
    final (:error, :warning) = await page.inviteToCampaign(person, product);
    if (error != null && context.mounted) {
      sheet.isSending.value = false;
      sheet.sendError.value = error;
      return;
    }
    if (context.mounted) Navigator.pop(context);
    showLeadSnack(
      error ?? warning ?? '${person.displayName} was invited',
      error: error != null,
      warning: warning != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final found = sheet.results.value;
      final rows = found ?? person.products;
      final picked = sheet.picked.value;
      return _Shell(
        title: 'Invite to a campaign',
        subtitle:
            'Choose the product ${person.displayName} will advertise. They get a notification and answer on their dashboard.',
        error: sheet.sendError.value,
        button: 'Send invitation',
        isBusy: sheet.isSending.value,
        onPressed: picked == null ? null : () => _send(context),
        children: [
          _SearchBox(sheet: sheet, hint: 'Product name or code'),
          const SizedBox(height: 12),
          Text(
            found == null ? 'Products they open most' : 'Search result',
            style: TextStyle(
              color: AppColors.homeTextColor3,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Flexible(
            child: rows.isEmpty
                ? _message(
                    sheet.searchError.value ??
                        (found == null
                            ? 'Search for a product above.'
                            : 'No product found.'),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: rows.length,
                    itemBuilder: (_, i) => _product(rows[i], picked),
                  ),
          ),
        ],
      );
    });
  }

  Widget _product(PotentialProduct p, PotentialProduct? picked) {
    final block = campaignBlock(person, p);
    final isPicked = picked?.id == p.id;
    final color = block != null
        ? const Color(0xFF64748B)
        : AppColors.homeTextColor1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isPicked
            ? AppColors.primaryColor.withValues(alpha: 0.12)
            : potentialFieldBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isPicked ? AppColors.primaryColor : potentialBorder,
          ),
        ),
        child: ListTile(
          dense: true,
          enabled: block == null && !sheet.isSending.value,
          selected: isPicked,
          onTap: () => sheet.picked.value = p,
          leading: Icon(
            isPicked
                ? Icons.radio_button_checked_rounded
                : block != null
                ? Icons.block_rounded
                : Icons.radio_button_off_rounded,
            color: isPicked ? AppColors.primaryColor : color,
            size: 20,
          ),
          title: Text(
            p.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 13.5),
          ),
          subtitle: Text(
            [
              if (p.sku.isNotEmpty) p.sku,
              if (p.opens > 0) 'opened ${p.opens}×',
              ?block,
            ].join(' · '),
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
          ),
        ),
      ),
    );
  }
}

class _AddSheet extends StatelessWidget {
  const _AddSheet({required this.page, required this.sheet});

  final PotentialDropshippersController page;
  final PotentialSearchController<DropshipperToAdd> sheet;

  Future<void> _add(DropshipperToAdd p) async {
    final error = await page.save(p.id, {'added': true});
    showLeadSnack(
      error ?? '${p.displayName} is on the list',
      error: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final found = sheet.results.value;
      // Read here, so this rebuilds when somebody was added.
      final onList = {
        for (final p in page.people)
          if (!p.isPutAway) p.id,
      };
      final saving = page.saving.toSet();
      return _Shell(
        title: 'Add a dropshipper',
        subtitle: 'They stay on the list, whatever their points are.',
        children: [
          _SearchBox(
            sheet: sheet,
            hint: 'Name, phone, email or ID',
            autofocus: true,
          ),
          const SizedBox(height: 8),
          Flexible(
            child: found == null || found.isEmpty
                ? _message(
                    sheet.searchError.value ??
                        (found == null
                            ? 'Write 2 letters or more.'
                            : 'Nobody found.'),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: found.length,
                    itemBuilder: (_, i) {
                      final p = found[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          p.displayName,
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          '${p.phone.isEmpty ? 'No phone' : p.phone} · ID ${p.id}',
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 12.5,
                          ),
                        ),
                        trailing: onList.contains(p.id)
                            ? Text(
                                'On the list',
                                style: TextStyle(
                                  color: AppColors.greenTextColor,
                                  fontSize: 12.5,
                                ),
                              )
                            : OutlinedButton(
                                onPressed: saving.contains(p.id)
                                    ? null
                                    : () => _add(p),
                                child: Text(
                                  saving.contains(p.id) ? 'Adding' : 'Add',
                                ),
                              ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }
}

class _TextSheet extends StatelessWidget {
  const _TextSheet({
    required this.sheet,
    required this.title,
    required this.subtitle,
    required this.button,
    required this.done,
    required this.canBeEmpty,
    required this.onSave,
    this.warning,
    this.help,
  });

  final PotentialTextController sheet;
  final String title;
  final String subtitle;
  final String button;

  /// Shown after it was saved.
  final String done;
  final bool canBeEmpty;

  /// Returns null on success, otherwise the message to show.
  final Future<String?> Function(String text) onSave;
  final String? warning;
  final String? help;

  Future<void> _save(BuildContext context) async {
    if (sheet.isSaving.value) return;
    sheet.isSaving.value = true;
    sheet.error.value = null;
    final error = await onSave(sheet.text.text.trim());
    if (error != null && context.mounted) {
      sheet.isSaving.value = false;
      sheet.error.value = error;
      return;
    }
    if (context.mounted) Navigator.pop(context);
    showLeadSnack(error ?? done, error: error != null);
  }

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: AppColors.homeTextColor3,
      fontSize: 12.5,
      height: 1.4,
    );
    return Obx(() {
      final length = sheet.length.value;
      final canSave = !sheet.isTooLong && (canBeEmpty || length > 0);
      return _Shell(
        title: title,
        subtitle: subtitle,
        error: sheet.error.value,
        button: button,
        isBusy: sheet.isSaving.value,
        onPressed: canSave ? () => _save(context) : null,
        children: [
          if (warning != null)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.golden.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                warning!,
                style: TextStyle(color: AppColors.golden, fontSize: 12.5),
              ),
            ),
          Flexible(
            child: TextField(
              controller: sheet.text,
              minLines: 4,
              maxLines: 8,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 14,
                height: 1.5,
              ),
              decoration: potentialField('Write here'),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '$length/${sheet.maxLength}',
                style: muted.copyWith(
                  color: sheet.isTooLong ? AppColors.redTextColor : null,
                ),
              ),
            ),
          ),
          if (help != null) Text(help!, style: muted),
        ],
      );
    });
  }
}
