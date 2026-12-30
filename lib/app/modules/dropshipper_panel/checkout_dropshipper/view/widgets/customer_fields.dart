import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/Color.dart';
import '../../../../login/views/widgets/auth_widgets.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../../products_dropshipper/model/product.dart' show taka;
import '../../controller/customer_form.dart';

/// Name, phone, delivery place and note of the customer.
class CustomerFields extends StatelessWidget {
  const CustomerFields(this.form, {super.key});

  final CustomerForm form;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AuthField(
        label: 'কাস্টমারের নাম',
        controller: form.nameField,
        isRequired: true,
        hint: 'পুরো নাম লিখুন',
        icon: Icons.person_outline_rounded,
        textCapitalization: TextCapitalization.words,
      ),
      AuthField(
        label: 'মোবাইল নম্বর',
        controller: form.phoneField,
        isRequired: true,
        hint: '01XXXXXXXXX (১১ ডিজিট)',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
      ),
      _AreaField(
        label: 'বিভাগ',
        list: form.division,
        onChosen: form.chooseDivision,
        onRetry: form.loadDivisions,
      ),
      _AreaField(
        label: 'জেলা',
        list: form.district,
        before: form.division,
        beforeText: 'আগে বিভাগ সিলেক্ট করুন',
        onChosen: form.chooseDistrict,
        onRetry: form.loadDistricts,
      ),
      _AreaField(
        label: 'থানা / উপজেলা',
        list: form.thana,
        before: form.district,
        beforeText: 'আগে জেলা সিলেক্ট করুন',
        onChosen: form.chooseThana,
        onRetry: form.loadThanas,
      ),
      Obx(_charge),
      AuthField(
        label: 'বিস্তারিত ডেলিভারি ঠিকানা',
        controller: form.addressField,
        isRequired: true,
        hint: 'বাড়ি নং, রোড নং, এলাকা, গ্রাম বা পরিচিত কোনো ল্যান্ডমার্ক',
        maxLines: 2,
        maxLength: 800,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
      ),
      ListenableBuilder(
        listenable: form.addressField,
        builder: (_, _) => Obx(_preview),
      ),
      AuthField(
        label: 'অর্ডার নোট',
        note: 'ঐচ্ছিক',
        controller: form.noteField,
        hint: 'যেমন: ডেলিভারির আগে কল দিন',
        maxLength: 500,
        textInputAction: TextInputAction.done,
      ),
    ],
  );

  Widget _charge() {
    if (form.district.chosen.value == null) return const SizedBox.shrink();
    final amount = form.charge.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 18,
            color: AppColors.accentBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: HomeText(
              form.charging.value
                  ? 'ডেলিভারি চার্জ হিসাব হচ্ছে…'
                  : amount == null
                  ? 'ডেলিভারি চার্জ হিসাব করা যায়নি'
                  : 'ডেলিভারি চার্জ: ${taka(amount)}'
                        '${form.zone.isEmpty ? '' : ' (${form.zone})'}',
              color: AppColors.homeTextColor1,
            ),
          ),
          if (form.chargeFailed.value)
            HomeSmallButton('আবার চেষ্টা করুন', onTap: form.loadCharge),
        ],
      ),
    );
  }

  Widget _preview() {
    final places = [
      form.thana.name,
      form.district.name,
    ].where((name) => name.isNotEmpty).join(', ');
    if (places.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: HomeText(
        form.addressField.text.trim().isEmpty
            ? 'ঠিকানার শেষে $places নিজে থেকে যুক্ত হবে।'
            : 'পূর্ণাঙ্গ ঠিকানা: ${form.address}',
        size: 12,
        color: AppColors.homeTextColor3,
      ),
    );
  }
}

/// Opens a list to choose from. Needs [before] to be chosen first.
class _AreaField extends StatelessWidget {
  const _AreaField({
    required this.label,
    required this.list,
    required this.onChosen,
    required this.onRetry,
    this.before,
    this.beforeText = '',
  });

  final String label;
  final AreaList list;
  final void Function(Area) onChosen;
  final VoidCallback onRetry;
  final AreaList? before;
  final String beforeText;

  @override
  Widget build(BuildContext context) => Obx(() {
    final chosen = list.chosen.value;
    final on = before == null || before!.chosen.value != null;
    final loading = list.loading.value;
    final failed = list.failed.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthLabel(label, isRequired: true),
          Semantics(
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: !on || loading
                  ? null
                  : failed
                  ? onRetry
                  : () => _pick(context),
              child: InputDecorator(
                isEmpty: chosen == null,
                decoration: authDecoration(
                  hint: !on
                      ? beforeText
                      : loading
                      ? 'লোড হচ্ছে…'
                      : failed
                      ? 'লোড হয়নি। আবার চেষ্টা করতে চাপ দিন'
                      : '$label সিলেক্ট করুন',
                  icon: Icons.location_on_outlined,
                  suffix: Icon(
                    failed ? Icons.refresh_rounded : Icons.expand_more_rounded,
                    color: AppColors.homeTextColor3,
                  ),
                ),
                child: chosen == null
                    ? null
                    : Text(chosen.name, style: authInputStyle),
              ),
            ),
          ),
        ],
      ),
    );
  });

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final area = await showModalBottomSheet<Area>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0E1521),
      builder: (_) => _AreaSheet(label, list.items.toList()),
    );
    if (area != null) onChosen(area);
  }
}

class _AreaSheet extends StatefulWidget {
  const _AreaSheet(this.title, this.items);

  final String title;
  final List<Area> items;

  @override
  State<_AreaSheet> createState() => _AreaSheetState();
}

class _AreaSheetState extends State<_AreaSheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final term = _search.trim().toLowerCase();
    final shown = [
      for (final item in widget.items)
        if (item.name.toLowerCase().contains(term)) item,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                child: TextField(
                  onChanged: (text) => setState(() => _search = text),
                  style: authInputStyle,
                  decoration: authDecoration(
                    hint: '${widget.title} খুঁজুন',
                    icon: Icons.search_rounded,
                  ),
                ),
              ),
              if (shown.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: HomeText('কিছু পাওয়া যায়নি'),
                ),
              Expanded(
                child: Material(
                  type: MaterialType.transparency,
                  child: ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (_, index) => ListTile(
                      dense: true,
                      onTap: () => Navigator.pop(context, shown[index]),
                      title: Text(
                        shown[index].name,
                        style: TextStyle(
                          color: AppColors.homeTextColor1,
                          fontSize: 14.5,
                        ),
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
