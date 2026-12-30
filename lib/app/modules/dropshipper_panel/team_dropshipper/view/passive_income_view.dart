import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../model/passive_income.dart';
import '../model/seller_team.dart';

class PassiveIncomeView extends GetView<RootDropshipperController> {
  const PassiveIncomeView({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    key: const PageStorageKey('passive-income'),
    padding: const EdgeInsets.all(12),
    children: [
      HomeCard(
        accent: AppColors.primaryColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HomeCardTitle('প্যাসিভ ইনকাম'),
            const HomeText(PassiveIncome.intro, size: 13.5),
            const SizedBox(height: 10),
            HomeSmallButton(
              'আমার টিম দেখুন',
              onTap: () => controller.open(DropshipperPaths.myTeam),
            ),
          ],
        ),
      ),
      for (final (value, text) in PassiveIncome.facts) _Fact(value, text),
      for (final (title, text) in PassiveIncome.articles)
        _card(title, [HomeText(text, size: 13.5)]),
      _card('কীভাবে প্যাসিভ ইনকাম করবেন?', [
        const HomeText(PassiveIncome.stepsIntro, size: 13.5),
        for (final (index, (title, text)) in PassiveIncome.steps.indexed)
          _numbered(index, text, title: title),
        const SizedBox(height: 14),
        _bold(PassiveIncome.code.$1),
        HomeText(PassiveIncome.code.$2),
      ]),
      _card('সেলস কমিশন রেট', [
        const HomeText(PassiveIncome.ratesIntro, size: 13.5),
        const SizedBox(height: 12),
        _rates(),
        const SizedBox(height: 8),
        HomeText(
          PassiveIncome.ratesNote,
          size: 12,
          color: AppColors.homeTextColor3,
        ),
      ]),
      _card('একটি টিম, অনেক সেলারের অগ্রযাত্রা', [
        const HomeText(PassiveIncome.longTerm, size: 13.5),
        for (final (value, text, more) in PassiveIncome.examples) ...[
          const SizedBox(height: 12),
          _bold(value, color: AppColors.primaryColor, size: 16),
          HomeText(text),
          if (more.isNotEmpty)
            HomeText(more, size: 12, color: AppColors.homeTextColor3),
        ],
        const SizedBox(height: 12),
        HomeText(PassiveIncome.examplesNote, size: 12, color: AppColors.golden),
      ]),
      _card('ResellerBrain-এর নীতি ও শর্তাবলী', [
        for (final (index, text) in PassiveIncome.rules.indexed)
          _numbered(index, text),
        const SizedBox(height: 12),
        HomeText(
          PassiveIncome.rulesNote,
          size: 12,
          color: AppColors.homeTextColor3,
        ),
      ]),
    ],
  );

  Widget _card(String title, List<Widget> children) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [HomeCardTitle(title), ...children],
    ),
  );

  Widget _bold(String text, {Color? color, double size = 14}) => Text(
    text,
    style: TextStyle(
      color: color ?? AppColors.homeTextColor1,
      fontSize: size,
      height: 1.5,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _numbered(int index, String text, {String? title}) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        _bold('${'১২৩'[index]}.', color: AppColors.primaryColor),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [if (title != null) _bold(title), HomeText(text)],
          ),
        ),
      ],
    ),
  );

  Widget _rates() {
    Widget cell(String text, {bool head = false, bool first = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Text(
            text,
            textAlign: first ? TextAlign.start : TextAlign.center,
            style: TextStyle(
              color: head ? AppColors.homeTextColor3 : AppColors.homeTextColor1,
              fontSize: 11.5,
              height: 1.4,
              fontWeight: head ? FontWeight.w600 : FontWeight.w700,
            ),
          ),
        );
    return Table(
      columnWidths: const {0: FlexColumnWidth(2.1)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(color: Color(0xFF1E293B)),
      ),
      children: [
        TableRow(
          children: [
            cell('অ্যাডমিন প্রাইস রেঞ্জ', head: true, first: true),
            for (final level in SellerTeam.levelNames.values)
              cell(level, head: true),
          ],
        ),
        for (final row in PassiveIncome.rates)
          TableRow(
            children: [
              for (final (index, text) in row.indexed)
                cell(text, first: index == 0),
            ],
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.value, this.text);

  final String value;
  final String text;

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(
      spacing: 12,
      children: [
        Text(
          value,
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        Expanded(child: HomeText(text)),
      ],
    ),
  );
}
