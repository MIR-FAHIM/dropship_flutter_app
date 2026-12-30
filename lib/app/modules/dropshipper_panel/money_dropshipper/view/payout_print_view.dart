import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../model/payout_invoice.dart';

void showPayoutPrint(PayoutInvoice invoice) =>
    Get.to<void>(() => PayoutPrintView(invoice), fullscreenDialog: true);

/// The invoice as it is printed. The phone's own print window opens over it; a
/// PDF is saved from there too.
class PayoutPrintView extends StatefulWidget {
  const PayoutPrintView(this.invoice, {super.key});

  final PayoutInvoice invoice;

  @override
  State<PayoutPrintView> createState() => _PayoutPrintViewState();
}

class _PayoutPrintViewState extends State<PayoutPrintView> {
  InAppWebViewController? _page;

  Future<void> _print() async {
    try {
      await _page?.printCurrentPage(
        settings: PrintJobSettings(jobName: widget.invoice.number),
      );
    } catch (_) {
      showLeadSnack('প্রিন্ট উইন্ডো খোলা যায়নি।', error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: AppColors.backgroundColor,
      foregroundColor: Colors.white,
      title: Text(widget.invoice.number, style: const TextStyle(fontSize: 16)),
      actions: [
        TextButton.icon(
          onPressed: _print,
          icon: const Icon(Icons.print_outlined, size: 19),
          label: const Text('Print / PDF'),
          style: TextButton.styleFrom(foregroundColor: AppColors.primaryColor),
        ),
      ],
    ),
    body: SafeArea(
      child: InAppWebView(
        initialData: InAppWebViewInitialData(data: widget.invoice.toHtml()),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: false,
          useWideViewPort: true,
          loadWithOverviewMode: true,
        ),
        onLoadStop: (page, _) {
          if (_page != null) return;
          _page = page;
          _print();
        },
      ),
    ),
  );
}
