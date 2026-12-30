import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../model/hire.dart';

/// Asks before a request or job is stopped, and why. Null when it goes on.
Future<String?> askToCancel(Hire hire) =>
    Get.dialog<String>(_CancelDialog(hire));

class _CancelDialog extends StatefulWidget {
  const _CancelDialog(this.hire);

  final Hire hire;

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  static const _reasons = [
    'স্টক শেষ',
    'বাজেট নেই',
    'রেজাল্ট ভালো না',
    'এখন দরকার নেই',
  ];

  final _reason = TextEditingController();
  bool _missing = false;

  bool get _active => widget.hire.isActive;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  List<String> get _points => widget.hire.moneyInUse
      ? const [
          'ResellerBrain অ্যাডের শেষ খরচ যাচাই করে কাজটি বন্ধ করবে।',
          'শুধু যাচাই করা অ্যাড খরচ কাটা হবে, সার্ভিস চার্জ কাটা হবে না।',
          'বাকি টাকা আনলক হবে।',
        ]
      : [
          _active
              ? 'কাজটি এখনই বন্ধ হবে, পরে আবার চালু করা যাবে না।'
              : 'রিকোয়েস্টটি বন্ধ হবে। চাইলে পরে নতুন রিকোয়েস্ট পাঠাতে পারবেন।',
          if (widget.hire.money?.status == 'locked')
            'লক করা পুরো টাকা আনলক হবে।'
          else if (!_active)
            'কোনো টাকা কাটা হবে না।',
        ];

  void _yes() {
    final reason = _reason.text.trim();
    if (_active && reason.isEmpty) {
      setState(() => _missing = true);
    } else {
      Navigator.pop(context, reason);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(
      _active ? 'কাজটি বন্ধ করতে চান?' : 'রিকোয়েস্টটি বাতিল করতে চান?',
    ),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final point in _points) Text('• $point'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          children: [
            for (final reason in _reasons)
              ProductChip(
                reason,
                selected: _reason.text == reason,
                onTap: () => setState(() {
                  _reason.text = reason;
                  _missing = false;
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _reason,
          maxLines: 3,
          minLines: 2,
          maxLength: 1000,
          onChanged: (_) => setState(() => _missing = false),
          decoration: InputDecoration(
            labelText: _active ? 'কারণ *' : 'কারণ',
            hintText: 'ResellerBrain এই কারণটি দেখবে',
            errorText: _missing ? 'এটি আগে লিখুন।' : null,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('না, থাক'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: AppColors.redTextColor),
        onPressed: _yes,
        child: Text(_active ? 'হ্যাঁ, কাজ বন্ধ করুন' : 'হ্যাঁ, বাতিল করুন'),
      ),
    ],
  );
}
