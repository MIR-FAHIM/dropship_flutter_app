import 'package:flutter/material.dart';

import '../../../../common/Color.dart';
import '../model/potential_person.dart';
import '../model/potential_text.dart';
import 'potential_style.dart';

/// One person: why they are here, what they look at, and the team's work with them.
class PotentialPersonCard extends StatelessWidget {
  const PotentialPersonCard({
    super.key,
    required this.person,
    required this.isSaving,
    required this.onCampaign,
    required this.onMarketing,
    required this.onWhatsApp,
    required this.onStatus,
    required this.onFollowUp,
    required this.onClearFollowUp,
    required this.onNote,
  });

  final PotentialPerson person;
  final bool isSaving;
  final VoidCallback onCampaign;
  final VoidCallback onMarketing;
  final VoidCallback onWhatsApp;
  final ValueChanged<String> onStatus;
  final VoidCallback onFollowUp;
  final VoidCallback onClearFollowUp;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final p = person;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: potentialCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: potentialBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _who(p),
          const SizedBox(height: 10),
          _step(p),
          const SizedBox(height: 10),
          _reasons(p),
          if (p.products.isNotEmpty)
            _section('Opens most', [
              for (final x in p.products)
                (
                  x.name,
                  '${x.opens}×${x.isOrderable ? '' : ' · cannot be ordered now'}',
                ),
            ]),
          if (p.recommended.isNotEmpty)
            _section('Campaign products', [
              for (final x in p.recommended) (x.name, campaignAnswerText(x)),
            ]),
          if (p.hire != null)
            _section('Professional marketing', [
              (p.hire!.title, hireText(p.hire!)),
            ])
          else if (p.marketingInvitedAt != null)
            _section('Professional marketing', [
              ('Invited ${dhakaDay(p.marketingInvitedAt!)}', 'No request yet'),
            ]),
          const SizedBox(height: 12),
          _actions(p),
          if (p.status == 'follow_up') _followUp(p),
          _note(p),
        ],
      ),
    );
  }

  TextStyle get _small => TextStyle(
    color: AppColors.homeTextColor2,
    fontSize: 12.5,
    height: 1.4,
  );
  TextStyle get _muted => _small.copyWith(color: AppColors.homeTextColor3);

  Widget _who(PotentialPerson p) {
    final (bg, fg) = switch (p.level) {
      'hot' => (AppColors.redColor, Colors.white),
      'warm' => (AppColors.golden, AppColors.textColorBlack),
      _ => (const Color(0xFF334155), AppColors.homeTextColor1),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 50),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                '${p.score}',
                style: TextStyle(
                  color: fg,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              Text(
                potentialLevels[p.level] ?? p.level,
                style: TextStyle(color: fg, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.displayName,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                [
                  p.phone.isEmpty ? 'No phone' : p.phone,
                  'ID ${p.id}',
                  if (p.joinedAt != null) 'joined ${dhakaDay(p.joinedAt!)}',
                ].join(' · '),
                style: _muted,
              ),
              Text(
                [
                  if (p.orders == 0)
                    'No order yet'
                  else
                    '${p.orders} ${p.orders == 1 ? 'order' : 'orders'}, ${p.ordersCompleted} completed'
                        '${p.lastOrderAt == null ? '' : ', last ${dhakaDay(p.lastOrderAt!)}'}',
                  if (p.lastOpenAt != null)
                    'last opened a product ${dhakaDay(p.lastOpenAt!)}',
                ].join(' · '),
                style: _small,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _step(PotentialPerson p) {
    final color = p.stage == 'running'
        ? AppColors.greenTextColor
        : AppColors.accentBlue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            stageText(p),
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Next: ${nextStep(p)}',
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _reasons(PotentialPerson p) {
    if (p.reasons.isEmpty) {
      return Text(
        p.added
            ? 'Added by the team, no points in the last days'
            : 'Nothing in the last days',
        style: _muted,
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final r in p.reasons)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: potentialFieldBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: potentialBorder),
            ),
            child: Text.rich(
              TextSpan(
                text: '${reasonText(r)} ',
                children: [
                  TextSpan(
                    text: '+${r.points}',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              style: _small.copyWith(fontSize: 12),
            ),
          ),
      ],
    );
  }

  /// A small heading with "name · detail" lines; a long name is cut, not the detail.
  Widget _section(String title, List<(String, String)> lines) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _muted.copyWith(fontWeight: FontWeight.w600)),
        for (final (name, detail) in lines)
          LayoutBuilder(
            builder: (context, box) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _small,
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                  child: Text(' · $detail', style: _muted),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _actions(PotentialPerson p) {
    Widget button(
      String label,
      IconData icon,
      Color bg,
      Color fg,
      VoidCallback? onPressed,
    ) => Expanded(
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: potentialBorder,
          disabledForegroundColor: AppColors.homeTextColor3,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );

    return Column(
      children: [
        Row(
          children: [
            button(
              'Campaign',
              Icons.campaign_rounded,
              AppColors.primaryColor,
              AppColors.textColorBlack,
              isSaving ? null : onCampaign,
            ),
            const SizedBox(width: 8),
            button(
              'Pro marketing',
              Icons.work_outline_rounded,
              const Color(0xFF334155),
              Colors.white,
              isSaving ? null : onMarketing,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: PotentialDropdown(
                label: 'Status of ${p.displayName}',
                value: p.status,
                options: {
                  for (final MapEntry(:key, :value)
                      in potentialStatuses.entries)
                    // "Ordered" is worked out by the server, nobody can choose it.
                    if (key != 'ordered' || p.status == 'ordered') key: value,
                },
                onChanged: isSaving ? null : onStatus,
              ),
            ),
            const SizedBox(width: 8),
            button(
              p.phone.isEmpty ? 'No phone' : 'WhatsApp',
              Icons.chat_rounded,
              potentialWaGreen,
              Colors.white,
              p.phone.isEmpty || isSaving ? null : onWhatsApp,
            ),
          ],
        ),
      ],
    );
  }

  Widget _followUp(PotentialPerson p) {
    final color = p.due ? AppColors.redTextColor : AppColors.homeTextColor2;
    final day = p.followUpOn;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.event_rounded, size: 17, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              day == null
                  ? 'No follow-up date'
                  : p.due
                  ? 'Follow up now (${plainDay(day)})'
                  : 'Follow up on ${plainDay(day)}',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: p.due ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: isSaving ? null : onFollowUp,
            child: Text(day == null ? 'Choose date' : 'Change'),
          ),
          if (day != null)
            IconButton(
              tooltip: 'Remove the date',
              onPressed: isSaving ? null : onClearFollowUp,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.homeTextColor3,
              ),
            ),
        ],
      ),
    );
  }

  Widget _note(PotentialPerson p) {
    final history = [
      if (p.contactedAt != null) 'Contacted ${dhakaDay(p.contactedAt!)}',
      if (p.updatedBy.isNotEmpty) p.updatedBy,
    ].join(', ');
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: isSaving ? null : onNote,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    size: 18,
                    color: AppColors.homeTextColor3,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      p.note.isEmpty ? 'Add a note' : p.note,
                      style: p.note.isEmpty ? _muted : _small,
                    ),
                  ),
                  if (isSaving)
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
            ),
          ),
          if (history.isNotEmpty)
            Text(history, style: _muted.copyWith(fontSize: 11.5)),
        ],
      ),
    );
  }
}
