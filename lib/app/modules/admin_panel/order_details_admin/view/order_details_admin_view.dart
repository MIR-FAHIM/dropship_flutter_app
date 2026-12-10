import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../common/Color.dart';
import '../controller/order_details_admin_controller.dart';
import '../model/order_details_admin_model.dart';

class OrderDetailsAdminView extends GetView<OrderDetailsAdminController> {
  const OrderDetailsAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          // 1. Ambient Cyber Grid Canvas
          Positioned.fill(
            child: CustomPaint(painter: _DarkAmbientGridPainter()),
          ),

          // 2. Top-Right Glowing Radial Orb (Teal)
          Positioned(
            top: -80,
            right: -80,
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

          // 3. Center-Left Glowing Radial Orb (Violet)
          Positioned(
            top: 280,
            left: -90,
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

          // 4. Main Body Scaffold Content
          SafeArea(
            child: Column(
              children: [
                // Cyber Navigation AppBar
                _CyberAppBar(controller: controller),

                // Main Reactive Body
                Expanded(
                  child: Obx(() {
                    final order = controller.orderDetails.value;

                    if (controller.isLoading.value && order == null) {
                      return const _OrderDetailsSkeleton();
                    }

                    if (controller.errorMessage.value != null &&
                        order == null) {
                      return _OrderDetailsError(
                        message: controller.errorMessage.value!,
                        onRetry: controller.loadOrderDetails,
                      );
                    }

                    if (order == null) {
                      return _OrderDetailsError(
                        message: 'Order details are unavailable.'.tr,
                        onRetry: controller.loadOrderDetails,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: controller.loadOrderDetails,
                      color: AppColors.primaryColor,
                      backgroundColor: AppColors.secondbackgroundColor,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        children: [
                          // 1. Hero Order Overview & Command Card
                          _OrderHeroCommandCard(
                            order: order,
                            controller: controller,
                          ),

                          const SizedBox(height: 16),

                          // 2. Financial Command Center
                          _SectionHeader(
                            title: 'Financial Reconciliation'.tr,
                            subtitle:
                                'Revenue, profit margins & payment status'.tr,
                            icon: Icons.account_balance_wallet_rounded,
                            accentColor: AppColors.primaryColor,
                          ),
                          const SizedBox(height: 10),
                          _FinancialCommandCenter(
                            order: order,
                            controller: controller,
                          ),

                          const SizedBox(height: 22),

                          // 3. Ordered Products & Inventory Breakdown
                          _SectionHeader(
                            title: 'Order Items'.tr,
                            subtitle:
                                'Purchased catalog units & line totals'.tr,
                            icon: Icons.inventory_2_rounded,
                            accentColor: AppColors.accentViolet,
                            badgeText: '${order.items.length} ${'SKUs'.tr}',
                          ),
                          const SizedBox(height: 10),
                          _OrderItemsSection(
                            items: order.items,
                            controller: controller,
                          ),

                          const SizedBox(height: 22),

                          // 4. Platform Ecosystem Matrix (Customer, Reseller, Vendor)
                          _SectionHeader(
                            title: 'Ecosystem Network'.tr,
                            subtitle:
                                'Customer, dropshipper & supplier details'.tr,
                            icon: Icons.hub_rounded,
                            accentColor: AppColors.accentBlue,
                          ),
                          const SizedBox(height: 10),
                          _EcosystemStakeholderMatrix(
                            order: order,
                            controller: controller,
                          ),

                          const SizedBox(height: 22),

                          // 5. Courier & Logistics Engine
                          _SectionHeader(
                            title: 'Logistics & Dispatch'.tr,
                            subtitle:
                                'Consignment tracking & delivery audit'.tr,
                            icon: Icons.local_shipping_rounded,
                            accentColor: AppColors.greenTextColor,
                          ),
                          const SizedBox(height: 10),
                          _LogisticsIntelligenceSection(
                            order: order,
                            controller: controller,
                          ),

                          // 6. Lifecycle Status Audit Trail
                          if (order.statusHistory.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            _SectionHeader(
                              title: 'Lifecycle Audit Trail'.tr,
                              subtitle:
                                  'Status transitions & timestamped logs'.tr,
                              icon: Icons.timeline_rounded,
                              accentColor: AppColors.golden,
                            ),
                            const SizedBox(height: 10),
                            _StatusTimelineSection(
                              history: order.statusHistory,
                            ),
                          ],

                          // 7. Special Instructions & Notes
                          if (order.note.isNotEmpty ||
                              order.adminNote.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            _SectionHeader(
                              title: 'Order Notes & Memo'.tr,
                              subtitle:
                                  'Customer request & internal audit memos'.tr,
                              icon: Icons.edit_note_rounded,
                              accentColor: const Color(0xFFFB923C),
                            ),
                            const SizedBox(height: 10),
                            _OrderNotesSection(
                              customerNote: order.note,
                              adminNote: order.adminNote,
                              controller: controller,
                            ),
                          ],

                          const SizedBox(height: 20),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cyber Navigation AppBar
// ---------------------------------------------------------------------------
class _CyberAppBar extends StatelessWidget {
  const _CyberAppBar({required this.controller});

  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final order = controller.orderDetails.value;
      final orderNumber = order != null
          ? (order.orderNumber.isNotEmpty ? order.orderNumber : '#${order.id}')
          : (controller.orderId != null ? '#${controller.orderId}' : '');

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          border: Border(
            bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        child: Row(
          children: [
            // Back Button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Get.back(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF101725),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Title & Order Reference
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryColor,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.6,
                              ),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'Order Details'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  if (orderNumber.isNotEmpty)
                    Text(
                      orderNumber,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                ],
              ),
            ),

            // Copy Summary Action Button
            if (order != null)
              IconButton(
                tooltip: 'Copy Order Summary'.tr,
                icon: Icon(
                  Icons.copy_all_rounded,
                  color: AppColors.homeTextColor2,
                  size: 20,
                ),
                onPressed: controller.copyOrderSummary,
              ),

            // Reload Action Button
            IconButton(
              tooltip: 'Refresh Order'.tr,
              icon: Icon(
                Icons.refresh_rounded,
                color: AppColors.homeTextColor2,
                size: 20,
              ),
              onPressed: controller.loadOrderDetails,
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// 1. Hero Order Overview & Command Card
// ---------------------------------------------------------------------------
class _OrderHeroCommandCard extends StatelessWidget {
  const _OrderHeroCommandCard({required this.order, required this.controller});

  final OrderDetailsAdminModel order;
  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    final statusColor = _orderStatusColor(order.statusName);
    final paymentColor = _paymentStatusColor(order.paymentStatus);
    final orderDisplayNumber = order.orderNumber.isNotEmpty
        ? order.orderNumber
        : '#${order.id}';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Order Number & Main Status
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Number with Copy Icon
                      InkWell(
                        onTap: () => controller.copyText(
                          orderDisplayNumber,
                          'Order Number'.tr,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              orderDisplayNumber,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.copy_rounded,
                              size: 14,
                              color: AppColors.homeTextColor3,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      // Placed Date & Time
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: AppColors.homeTextColor3,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${'Placed'.tr}: ${_formatDateTime(order.createdAt)}',
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                          boxShadow: [
                            BoxShadow(
                              color: statusColor.withValues(alpha: 0.7),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        order.statusName.isEmpty
                            ? 'Processing'.tr
                            : order.statusName,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Secondary Status Tag Pills
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                // Payment Status Tag
                _StatusBadge(
                  label: order.paymentStatus.isNotEmpty
                      ? order.paymentStatus.toUpperCase()
                      : 'UNPAID',
                  color: paymentColor,
                  icon: Icons.payments_rounded,
                ),

                // Consignment Tag
                _StatusBadge(
                  label: order.hasConsignment
                      ? 'CONSIGNMENT CREATED'.tr
                      : 'NO CONSIGNMENT'.tr,
                  color: order.hasConsignment
                      ? AppColors.accentViolet
                      : AppColors.homeTextColor3,
                  icon: Icons.local_shipping_rounded,
                ),

                // CarryBee Paid Tag
                if (order.isCarrybeePaid)
                  _StatusBadge(
                    label: 'CARRYBEE PAID'.tr,
                    color: AppColors.greenTextColor,
                    icon: Icons.check_circle_outline_rounded,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Divider(height: 1, color: Colors.white.withValues(alpha: 0.06)),

          // Quick Action Bar (Call Customer, WhatsApp, Copy Address)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // Call Customer Button
                Expanded(
                  child: _HeroActionButton(
                    icon: CupertinoIcons.phone_fill,
                    label: 'Call Client'.tr,
                    color: AppColors.primaryColor,
                    onTap: () => controller.makePhoneCall(order.customerPhone),
                  ),
                ),
                const SizedBox(width: 8),

                // WhatsApp Customer Button
                Expanded(
                  child: _HeroActionButton(
                    icon: Icons.chat_bubble_rounded,
                    label: 'WhatsApp'.tr,
                    color: AppColors.greenTextColor,
                    onTap: () => controller.openWhatsApp(order.customerPhone),
                  ),
                ),
                const SizedBox(width: 8),

                // Copy Address Button
                Expanded(
                  child: _HeroActionButton(
                    icon: Icons.location_on_rounded,
                    label: 'Address'.tr,
                    color: AppColors.accentBlue,
                    onTap: () => controller.copyText(
                      order.shippingAddress,
                      'Shipping Address'.tr,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
// 2. Financial Command Center & Ledger
// ---------------------------------------------------------------------------
class _FinancialCommandCenter extends StatelessWidget {
  const _FinancialCommandCenter({
    required this.order,
    required this.controller,
  });

  final OrderDetailsAdminModel order;
  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 4-Card Primary Financial Matrix
        Row(
          children: [
            // Total Order Amount
            Expanded(
              child: _FinancialTile(
                title: 'Total Order'.tr,
                amount: _formatMoney(order.total),
                subtitle: 'Customer invoice'.tr,
                icon: Icons.receipt_long_rounded,
                accentColor: AppColors.primaryColor,
              ),
            ),
            const SizedBox(width: 10),
            // Reseller Profit Margin
            Expanded(
              child: _FinancialTile(
                title: 'Reseller Profit'.tr,
                amount: _formatMoney(order.resellerProfit),
                subtitle: 'Partner commission'.tr,
                icon: Icons.trending_up_rounded,
                accentColor: AppColors.greenTextColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            // Advance Collected
            Expanded(
              child: _FinancialTile(
                title: 'Advance Paid'.tr,
                amount: _formatMoney(order.advanceAmount),
                subtitle: order.advancePaymentMethod.isNotEmpty
                    ? order.advancePaymentMethod
                    : 'No advance'.tr,
                icon: Icons.verified_rounded,
                accentColor: AppColors.accentBlue,
              ),
            ),
            const SizedBox(width: 10),
            // Remaining COD
            Expanded(
              child: _FinancialTile(
                title: 'Remaining COD'.tr,
                amount: _formatMoney(order.remainingCod),
                subtitle: 'To collect on delivery'.tr,
                icon: Icons.payments_rounded,
                accentColor: AppColors.golden,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Comprehensive Financial Breakdown Ledger Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF101725),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ledger Breakdown'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'AUDITED'.tr,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              _LedgerLine(
                label: 'Products Subtotal'.tr,
                amount: _formatMoney(order.subtotal),
              ),
              _LedgerLine(
                label: 'Reseller Cost Basis'.tr,
                amount: _formatMoney(order.resellerPrice),
              ),
              _LedgerLine(
                label: 'Shipping Fee'.tr,
                amount: '+ ${_formatMoney(order.shippingFee)}',
                textColor: AppColors.accentBlue,
              ),
              if (order.discount > 0)
                _LedgerLine(
                  label: 'Discount Applied'.tr,
                  amount: '- ${_formatMoney(order.discount)}',
                  textColor: AppColors.redTextColor,
                ),
              if (order.advanceAmount > 0)
                _LedgerLine(
                  label: 'Advance Paid'.tr,
                  amount: '- ${_formatMoney(order.advanceAmount)}',
                  textColor: AppColors.greenTextColor,
                ),

              const SizedBox(height: 8),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.07)),
              const SizedBox(height: 10),

              // Final COD Collection Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Net Collectable COD'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatMoney(order.remainingCod),
                    style: TextStyle(
                      color: AppColors.golden,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),

              // Advance Transaction Audit (if present)
              if (order.advanceTransactionId.isNotEmpty ||
                  order.advanceSenderPhone.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C131D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.accentBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.receipt_rounded,
                            size: 14,
                            color: AppColors.accentBlue,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Advance Transaction Audit'.tr,
                            style: TextStyle(
                              color: AppColors.accentBlue,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            order.advanceStatus.toUpperCase(),
                            style: TextStyle(
                              color: _paymentStatusColor(order.advanceStatus),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (order.advanceTransactionId.isNotEmpty)
                        _AuditDetailRow(
                          label: 'Trx ID'.tr,
                          value: order.advanceTransactionId,
                          onCopy: () => controller.copyText(
                            order.advanceTransactionId,
                            'Transaction ID'.tr,
                          ),
                        ),
                      if (order.advanceSenderPhone.isNotEmpty)
                        _AuditDetailRow(
                          label: 'Sender Phone'.tr,
                          value: order.advanceSenderPhone,
                          onCopy: () => controller.copyText(
                            order.advanceSenderPhone,
                            'Sender Phone'.tr,
                          ),
                        ),
                      if (order.advancePaymentMethod.isNotEmpty)
                        _AuditDetailRow(
                          label: 'Gateway / Method'.tr,
                          value: order.advancePaymentMethod,
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FinancialTile extends StatelessWidget {
  const _FinancialTile({
    required this.title,
    required this.amount,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String amount;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withValues(alpha: 0.15),
                ),
                child: Icon(icon, size: 14, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: TextStyle(
              color: accentColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _LedgerLine extends StatelessWidget {
  const _LedgerLine({
    required this.label,
    required this.amount,
    this.textColor,
  });

  final String label;
  final String amount;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.homeTextColor2, fontSize: 12),
          ),
          Text(
            amount,
            style: TextStyle(
              color: textColor ?? AppColors.homeTextColor1,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditDetailRow extends StatelessWidget {
  const _AuditDetailRow({
    required this.label,
    required this.value,
    this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onCopy != null)
            InkWell(
              onTap: onCopy,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  Icons.copy_rounded,
                  size: 13,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Ordered Products & Inventory Breakdown
// ---------------------------------------------------------------------------
class _OrderItemsSection extends StatelessWidget {
  const _OrderItemsSection({required this.items, required this.controller});

  final List<OrderDetailsItemAdminModel> items;
  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF101725),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Center(
          child: Text(
            'No items recorded for this order.'.tr,
            style: TextStyle(color: AppColors.homeTextColor3),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _OrderItemCard(item: items[i], controller: controller),
          if (i < items.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _OrderItemCard extends StatelessWidget {
  const _OrderItemCard({required this.item, required this.controller});

  final OrderDetailsItemAdminModel item;
  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Thumbnail
              _ProductThumbnail(imageUrl: item.productImageUrl),

              const SizedBox(width: 12),

              // Title, SKU & Shop
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName.isNotEmpty
                          ? item.productName
                          : 'Standard Catalog Product'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // SKU Chip with Copy
                    if (item.sku.isNotEmpty)
                      InkWell(
                        onTap: () =>
                            controller.copyText(item.sku, 'Product SKU'.tr),
                        borderRadius: BorderRadius.circular(4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF162032),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                              ),
                              child: Text(
                                'SKU: ${item.sku}',
                                style: TextStyle(
                                  color: AppColors.accentViolet,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.copy_rounded,
                              size: 11,
                              color: AppColors.homeTextColor3,
                            ),
                          ],
                        ),
                      ),

                    if (item.shopName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.storefront_rounded,
                            size: 12,
                            color: AppColors.homeTextColor3,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.shopName,
                              style: TextStyle(
                                color: AppColors.homeTextColor3,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Line Total Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatMoney(item.lineTotal),
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Qty: ${item.quantity}',
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Unit Price & Profit Grid
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0C131D),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ItemMetricSnippet(
                  label: 'Unit Price'.tr,
                  value: _formatMoney(item.unitPrice),
                  color: AppColors.homeTextColor2,
                ),
                _ItemMetricSnippet(
                  label: 'Admin Cost'.tr,
                  value: _formatMoney(item.adminPrice),
                  color: AppColors.accentBlue,
                ),
                _ItemMetricSnippet(
                  label: 'Reseller Profit'.tr,
                  value: '+ ${_formatMoney(item.resellerProfit)}',
                  color: AppColors.greenTextColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFF141D2B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: imageUrl.isEmpty
            ? Icon(
                Icons.image_not_supported_rounded,
                size: 24,
                color: AppColors.homeTextColor3,
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.broken_image_rounded,
                  size: 24,
                  color: AppColors.homeTextColor3,
                ),
              ),
      ),
    );
  }
}

class _ItemMetricSnippet extends StatelessWidget {
  const _ItemMetricSnippet({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.homeTextColor3, fontSize: 9.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Platform Ecosystem Matrix (Customer, Reseller, Vendor)
// ---------------------------------------------------------------------------
class _EcosystemStakeholderMatrix extends StatelessWidget {
  const _EcosystemStakeholderMatrix({
    required this.order,
    required this.controller,
  });

  final OrderDetailsAdminModel order;
  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    final location = [
      if (order.area.isNotEmpty) order.area,
      if (order.district.isNotEmpty) order.district,
      if (order.zone.isNotEmpty) order.zone,
    ].join(', ');

    return Column(
      children: [
        // 1. Customer & Shipping Destination Card
        _StakeholderCard(
          title: 'Recipient Customer'.tr,
          icon: Icons.person_rounded,
          accentColor: AppColors.accentBlue,
          badgeText: 'END CONSUMER'.tr,
          children: [
            _StakeholderDetailRow(
              icon: Icons.badge_rounded,
              label: 'Customer Name'.tr,
              value: order.customerName.isNotEmpty
                  ? order.customerName
                  : 'Customer'.tr,
              onCopy: () =>
                  controller.copyText(order.customerName, 'Customer Name'.tr),
            ),
            _StakeholderDetailRow(
              icon: CupertinoIcons.phone_fill,
              label: 'Phone Number'.tr,
              value: order.customerPhone,
              isPhone: true,
              onCall: () => controller.makePhoneCall(order.customerPhone),
              onWhatsApp: () => controller.openWhatsApp(order.customerPhone),
              onCopy: () =>
                  controller.copyText(order.customerPhone, 'Customer Phone'.tr),
            ),
            _StakeholderDetailRow(
              icon: Icons.location_on_rounded,
              label: 'Shipping Address'.tr,
              value: order.shippingAddress.isNotEmpty
                  ? order.shippingAddress
                  : 'No address recorded'.tr,
              onCopy: () => controller.copyText(
                order.shippingAddress,
                'Shipping Address'.tr,
              ),
            ),
            if (location.isNotEmpty)
              _StakeholderDetailRow(
                icon: Icons.map_rounded,
                label: 'Territory'.tr,
                value: location,
              ),
          ],
        ),

        const SizedBox(height: 12),

        // 2. Dropshipper / Reseller Partner Card
        _StakeholderCard(
          title: 'Dropshipper / Reseller'.tr,
          icon: Icons.storefront_rounded,
          accentColor: AppColors.greenTextColor,
          badgeText: 'DISTRIBUTOR'.tr,
          children: [
            _StakeholderDetailRow(
              icon: Icons.account_circle_rounded,
              label: 'Partner Name'.tr,
              value: order.resellerName.isNotEmpty
                  ? order.resellerName
                  : 'Dropshipper'.tr,
              onCopy: () =>
                  controller.copyText(order.resellerName, 'Reseller Name'.tr),
            ),
            _StakeholderDetailRow(
              icon: CupertinoIcons.phone_fill,
              label: 'Partner Phone'.tr,
              value: order.resellerPhone,
              isPhone: true,
              onCall: () => controller.makePhoneCall(order.resellerPhone),
              onWhatsApp: () => controller.openWhatsApp(order.resellerPhone),
              onCopy: () =>
                  controller.copyText(order.resellerPhone, 'Reseller Phone'.tr),
            ),
            if (order.resellerEmail.isNotEmpty)
              _StakeholderDetailRow(
                icon: Icons.email_rounded,
                label: 'Partner Email'.tr,
                value: order.resellerEmail,
                onCopy: () => controller.copyText(
                  order.resellerEmail,
                  'Reseller Email'.tr,
                ),
              ),
            _StakeholderDetailRow(
              icon: Icons.monetization_on_rounded,
              label: 'Net Order Commission'.tr,
              value: '+ ${_formatMoney(order.resellerProfit)}',
              highlightColor: AppColors.greenTextColor,
            ),
          ],
        ),

        const SizedBox(height: 12),

        // 3. Vendor / Supplier Partner Card
        _StakeholderCard(
          title: 'Vendor / Merchant'.tr,
          icon: Icons.inventory_2_rounded,
          accentColor: AppColors.accentViolet,
          badgeText: 'SUPPLIER'.tr,
          children: [
            _StakeholderDetailRow(
              icon: Icons.store_rounded,
              label: 'Store Name'.tr,
              value: order.vendorName.isNotEmpty
                  ? order.vendorName
                  : 'Verified Merchant'.tr,
              onCopy: () =>
                  controller.copyText(order.vendorName, 'Vendor Shop'.tr),
            ),
            if (order.vendorContact.isNotEmpty)
              _StakeholderDetailRow(
                icon: Icons.person_outline_rounded,
                label: 'Contact Person'.tr,
                value: order.vendorContact,
              ),
            if (_extractPhone(order.vendor).isNotEmpty)
              _StakeholderDetailRow(
                icon: CupertinoIcons.phone_fill,
                label: 'Vendor Contact'.tr,
                value: _extractPhone(order.vendor),
                isPhone: true,
                onCall: () =>
                    controller.makePhoneCall(_extractPhone(order.vendor)),
                onWhatsApp: () =>
                    controller.openWhatsApp(_extractPhone(order.vendor)),
                onCopy: () => controller.copyText(
                  _extractPhone(order.vendor),
                  'Vendor Phone'.tr,
                ),
              ),
            if (order.vendor['shop_type'] != null)
              _StakeholderDetailRow(
                icon: Icons.category_rounded,
                label: 'Merchant Tier'.tr,
                value: '${order.vendor['shop_type']}'.toUpperCase(),
              ),
          ],
        ),
      ],
    );
  }

  String _extractPhone(Map<String, dynamic> vendor) {
    final wp = vendor['whatsapp']?.toString() ?? '';
    if (wp.isNotEmpty) return wp;
    return vendor['phone']?.toString() ?? '';
  }
}

class _StakeholderCard extends StatelessWidget {
  const _StakeholderCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.badgeText,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final String badgeText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  color: accentColor.withValues(alpha: 0.15),
                ),
                child: Icon(icon, size: 16, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.white.withValues(alpha: 0.05)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _StakeholderDetailRow extends StatelessWidget {
  const _StakeholderDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isPhone = false,
    this.highlightColor,
    this.onCall,
    this.onWhatsApp,
    this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isPhone;
  final Color? highlightColor;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppColors.homeTextColor3),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: highlightColor ?? AppColors.homeTextColor1,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (isPhone) ...[
            if (onCall != null)
              InkWell(
                onTap: onCall,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    CupertinoIcons.phone_fill,
                    size: 14,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
            if (onWhatsApp != null)
              InkWell(
                onTap: onWhatsApp,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    Icons.chat_bubble_rounded,
                    size: 14,
                    color: AppColors.greenTextColor,
                  ),
                ),
              ),
          ],
          if (onCopy != null)
            InkWell(
              onTap: onCopy,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Icon(
                  Icons.copy_rounded,
                  size: 13,
                  color: AppColors.homeTextColor3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Courier & Logistics Engine
// ---------------------------------------------------------------------------
class _LogisticsIntelligenceSection extends StatelessWidget {
  const _LogisticsIntelligenceSection({
    required this.order,
    required this.controller,
  });

  final OrderDetailsAdminModel order;
  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.greenTextColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      color: AppColors.greenTextColor.withValues(alpha: 0.15),
                    ),
                    child: Icon(
                      Icons.local_shipping_rounded,
                      size: 16,
                      color: AppColors.greenTextColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Courier Audit & Settlement'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: order.hasConsignment
                      ? AppColors.greenTextColor.withValues(alpha: 0.15)
                      : AppColors.homeTextColor3.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.hasConsignment
                      ? 'CONSIGNMENT ACTIVE'.tr
                      : 'NOT DISPATCHED'.tr,
                  style: TextStyle(
                    color: order.hasConsignment
                        ? AppColors.greenTextColor
                        : AppColors.homeTextColor3,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _LogisticsDataRow(
            label: 'Courier Account Owner'.tr,
            value: order.courierAccountOwner.isNotEmpty
                ? order.courierAccountOwner
                : 'Default Hub'.tr,
          ),
          _LogisticsDataRow(
            label: 'Payout Status'.tr,
            value: order.courierPayoutStatus.isNotEmpty
                ? order.courierPayoutStatus
                : 'Pending Settlement'.tr,
            valueColor: _paymentStatusColor(order.courierPayoutStatus),
          ),
          _LogisticsDataRow(
            label: 'Actual Courier Fee'.tr,
            value: _formatMoneyNullable(order.actualCourierFee),
          ),
          _LogisticsDataRow(
            label: 'Actual COD Fee'.tr,
            value: _formatMoneyNullable(order.actualCodFee),
          ),
          _LogisticsDataRow(
            label: 'Total Actual Courier Cost'.tr,
            value: _formatMoneyNullable(order.actualCourierCost),
            valueColor: AppColors.accentCoral,
          ),
          _LogisticsDataRow(
            label: 'Courier Net Settlement'.tr,
            value: _formatMoneyNullable(order.courierNetPayout),
            valueColor: AppColors.primaryColor,
          ),
          _LogisticsDataRow(
            label: 'Cost Confirmed'.tr,
            value: order.courierCostConfirmed
                ? 'Audited & Confirmed'.tr
                : 'Pending Audit'.tr,
            valueColor: order.courierCostConfirmed
                ? AppColors.greenTextColor
                : AppColors.golden,
          ),

          // Delivery Man Card (if assigned)
          if (order.deliveryMan.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0C131D),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryColor.withValues(alpha: 0.15),
                    ),
                    child: Icon(
                      Icons.delivery_dining_rounded,
                      size: 18,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${order.deliveryMan['name'] ?? 'Delivery Executive'.tr}',
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${order.deliveryMan['phone'] ?? ''}',
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (order.deliveryMan['phone'] != null)
                    IconButton(
                      icon: Icon(
                        CupertinoIcons.phone_fill,
                        color: AppColors.primaryColor,
                        size: 16,
                      ),
                      onPressed: () => controller.makePhoneCall(
                        '${order.deliveryMan['phone']}',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LogisticsDataRow extends StatelessWidget {
  const _LogisticsDataRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.homeTextColor1,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Lifecycle Status Audit Trail
// ---------------------------------------------------------------------------
class _StatusTimelineSection extends StatelessWidget {
  const _StatusTimelineSection({required this.history});

  final List<OrderStatusHistoryAdminModel> history;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < history.length; i++)
            _TimelineNode(
              event: history[i],
              isFirst: i == 0,
              isLast: i == history.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({
    required this.event,
    required this.isFirst,
    required this.isLast,
  });

  final OrderStatusHistoryAdminModel event;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final statusColor = _orderStatusColor(event.statusName);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Indicator & Connector Line
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isFirst ? statusColor : const Color(0xFF1C2738),
                  border: Border.all(color: statusColor, width: 2),
                  boxShadow: isFirst
                      ? [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.white.withValues(alpha: 0.08),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        event.statusName.isNotEmpty
                            ? event.statusName
                            : (event.source.isNotEmpty
                                  ? event.source
                                  : 'Status Transition'.tr),
                        style: TextStyle(
                          color: isFirst
                              ? Colors.white
                              : AppColors.homeTextColor1,
                          fontSize: 13,
                          fontWeight: isFirst
                              ? FontWeight.bold
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (event.source.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141D2B),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            event.source.toUpperCase(),
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (event.note.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      event.note,
                      style: TextStyle(
                        color: AppColors.homeTextColor2,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                  if (event.createdAt.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      _formatDateTime(event.createdAt),
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 10,
                      ),
                    ),
                  ],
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
// 7. Special Instructions & Notes
// ---------------------------------------------------------------------------
class _OrderNotesSection extends StatelessWidget {
  const _OrderNotesSection({
    required this.customerNote,
    required this.adminNote,
    required this.controller,
  });

  final String customerNote;
  final String adminNote;
  final OrderDetailsAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (customerNote.isNotEmpty)
          _NoteBubbleCard(
            title: 'Customer Note / Delivery Request'.tr,
            content: customerNote,
            icon: Icons.chat_bubble_outline_rounded,
            color: AppColors.accentBlue,
            onCopy: () => controller.copyText(customerNote, 'Customer Note'.tr),
          ),
        if (customerNote.isNotEmpty && adminNote.isNotEmpty)
          const SizedBox(height: 10),
        if (adminNote.isNotEmpty)
          _NoteBubbleCard(
            title: 'Internal Administrative Memo'.tr,
            content: adminNote,
            icon: Icons.security_rounded,
            color: AppColors.golden,
            onCopy: () => controller.copyText(adminNote, 'Admin Note'.tr),
          ),
      ],
    );
  }
}

class _NoteBubbleCard extends StatelessWidget {
  const _NoteBubbleCard({
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
    required this.onCopy,
  });

  final String title;
  final String content;
  final IconData icon;
  final Color color;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              InkWell(
                onTap: onCopy,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 13,
                    color: AppColors.homeTextColor3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section Header Component
// ---------------------------------------------------------------------------
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.badgeText,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            color: accentColor.withValues(alpha: 0.15),
          ),
          child: Icon(icon, size: 16, color: accentColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
        if (badgeText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeText!,
              style: TextStyle(
                color: accentColor,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shimmer Skeleton Placeholder
// ---------------------------------------------------------------------------
class _OrderDetailsSkeleton extends StatelessWidget {
  const _OrderDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF131D2E),
      highlightColor: const Color(0xFF1F2C42),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Error Card State
// ---------------------------------------------------------------------------
class _OrderDetailsError extends StatelessWidget {
  const _OrderDetailsError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF101725),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.redTextColor.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.redTextColor.withValues(alpha: 0.15),
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.redTextColor,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Unable to Load Order'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text('Retry'.tr),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.textColorBlack,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
// Ambient Grid Painter
// ---------------------------------------------------------------------------
class _DarkAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.015)
      ..strokeWidth = 1.0;

    const step = 40.0;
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

// ---------------------------------------------------------------------------
// Helper Methods & Formatters
// ---------------------------------------------------------------------------
String _formatMoney(double value) => '৳${value.toStringAsFixed(2)}';

String _formatMoneyNullable(double? value) =>
    value == null ? '—' : _formatMoney(value);

String _formatDateTime(String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value.isEmpty ? '—' : value;
  final monthStr = _monthAbbr(parsed.month);
  final hour = parsed.hour.toString().padLeft(2, '0');
  final minute = parsed.minute.toString().padLeft(2, '0');
  return '${parsed.day} $monthStr ${parsed.year} · $hour:$minute';
}

String _monthAbbr(int month) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  if (month >= 1 && month <= 12) return months[month - 1];
  return '';
}

Color _orderStatusColor(String status) {
  final s = status.toLowerCase();
  if (s.contains('deliver') ||
      s.contains('complete') ||
      s.contains('success')) {
    return AppColors.greenTextColor;
  } else if (s.contains('confirm') || s.contains('accept')) {
    return AppColors.primaryColor;
  } else if (s.contains('process') ||
      s.contains('dispatch') ||
      s.contains('transit') ||
      s.contains('ship')) {
    return AppColors.accentViolet;
  } else if (s.contains('cancel') ||
      s.contains('fail') ||
      s.contains('return') ||
      s.contains('reject')) {
    return AppColors.redTextColor;
  } else if (s.contains('hold') ||
      s.contains('delay') ||
      s.contains('pending')) {
    return AppColors.golden;
  }
  return AppColors.accentBlue;
}

Color _paymentStatusColor(String status) {
  final s = status.toLowerCase();
  if (s.contains('paid') && !s.contains('unpaid')) {
    return AppColors.greenTextColor;
  } else if (s.contains('unpaid')) {
    return AppColors.redTextColor;
  } else if (s.contains('partial')) {
    return AppColors.golden;
  }
  return AppColors.homeTextColor3;
}
