import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../controller/support_ticket_admin_controller.dart';
import '../model/support_ticket_admin_model.dart';

/// Support Tickets — elevated dark-mode version of `/admin-panel/support-tickets`.
class SupportTicketAdminView extends GetView<SupportTicketAdminController> {
  const SupportTicketAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    controller.ensureLoaded();
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          // Ambient Cyber Grid Canvas
          Positioned.fill(
            child: CustomPaint(painter: _SupportAmbientGridPainter()),
          ),

          // Main Scrollable Area
          Obx(() {
            final visible = controller.visible;
            return RefreshIndicator(
              onRefresh: controller.load,
              color: AppColors.primaryColor,
              backgroundColor: const Color(0xFF101725),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _Summary(controller: controller)),
                  SliverToBoxAdapter(child: _Search(controller: controller)),
                  SliverToBoxAdapter(child: _Filters(controller: controller)),
                  ..._body(context, visible),
                  const SliverToBoxAdapter(child: SizedBox(height: 36)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    List<SupportTicketAdminModel> visible,
  ) {
    if (controller.isLoading.value && controller.tickets.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(56),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    color: AppColors.primaryColor,
                    strokeWidth: 2.5,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Loading support tickets…',
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }
    if (controller.errorMessage.value != null && controller.tickets.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF101725),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.redTextColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 38,
                    color: AppColors.redTextColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: AppColors.textColorBlack,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: controller.load,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(
                      'Retry',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }
    if (visible.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF101725),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.confirmation_number_outlined,
                      size: 40,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    controller.searchQuery.value.isNotEmpty ||
                            controller.filterStatus.value.isNotEmpty
                        ? 'No Matching Tickets'
                        : 'No Tickets Found',
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    controller.searchQuery.value.isNotEmpty ||
                            controller.filterStatus.value.isNotEmpty
                        ? 'Try clearing your search query or status filter to see other tickets.'
                        : 'There are currently no support tickets logged in the system.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  if (controller.filterStatus.value.isNotEmpty ||
                      controller.searchQuery.value.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                        side: BorderSide(
                          color: AppColors.primaryColor.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        controller.searchController.clear();
                        controller.setFilter('');
                      },
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                      label: const Text(
                        'Reset Filters',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        sliver: SliverList.builder(
          itemCount: visible.length,
          itemBuilder: (context, i) => _TicketCard(
            ticket: visible[i],
            controller: controller,
            onManage: () => _showManageSheet(context, controller, visible[i]),
          ),
        ),
      ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Ambient Cyber Grid Painter
// ---------------------------------------------------------------------------

class _SupportAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.22)
      ..strokeWidth = 0.5;

    const step = 42.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Top-Right Glowing Cyan/Teal Orb
    final cyanGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFF38BDF8).withValues(alpha: 0.08),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(size.width * 0.9, 80), radius: 180),
          );
    canvas.drawCircle(Offset(size.width * 0.9, 80), 180, cyanGlow);

    // Mid-Left Glowing Violet Orb
    final violetGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFA78BFA).withValues(alpha: 0.06),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.1, size.height * 0.35),
              radius: 170,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.35),
      170,
      violetGlow,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Cyber Incident Matrix / KPI Carousel
// ---------------------------------------------------------------------------

class _Summary extends StatelessWidget {
  const _Summary({required this.controller});

  final SupportTicketAdminController controller;

  @override
  Widget build(BuildContext context) {
    final cards = <(String, String, Color, IconData)>[
      ('Total', '', const Color(0xFF818CF8), Icons.confirmation_number_rounded),
      ('Open', 'open', const Color(0xFFFBBF24), Icons.error_outline_rounded),
      (
        'In Progress',
        'in progress',
        const Color(0xFF38BDF8),
        Icons.autorenew_rounded,
      ),
      (
        'Resolved',
        'resolved',
        const Color(0xFF34D399),
        Icons.check_circle_rounded,
      ),
      ('Closed', 'closed', const Color(0xFF94A3B8), Icons.lock_outline_rounded),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'SUPPORT TICKETS DESK',
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Obx(
                () => Text(
                  '${controller.tickets.length} total issues',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 78,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final (label, status, color, icon) in cards)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Obx(() {
                      final isSelected =
                          controller.filterStatus.value.toLowerCase() ==
                          status.toLowerCase();
                      return InkWell(
                        onTap: () => controller.setFilter(status),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 112,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withValues(alpha: 0.16)
                                : const Color(0xFF101725),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? color
                                  : const Color(0xFF1E293B),
                              width: isSelected ? 1.8 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.22),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    label.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected
                                          ? color
                                          : AppColors.homeTextColor3,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  Icon(
                                    icon,
                                    size: 13,
                                    color: isSelected
                                        ? color
                                        : AppColors.homeTextColor3,
                                  ),
                                ],
                              ),
                              Text(
                                '${controller.countFor(status)}',
                                style: TextStyle(
                                  color: isSelected
                                      ? color
                                      : AppColors.homeTextColor1,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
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
// Search Bar
// ---------------------------------------------------------------------------

class _Search extends StatelessWidget {
  const _Search({required this.controller});

  final SupportTicketAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: TextField(
        controller: controller.searchController,
        style: TextStyle(color: AppColors.homeTextColor1, fontSize: 13.5),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: const Color(0xFF101725),
          hintText: 'Search by Ticket #, title, user, phone, order ID…',
          hintStyle: TextStyle(
            color: AppColors.homeTextColor3.withValues(alpha: 0.7),
            fontSize: 13,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.primaryColor,
            size: 20,
          ),
          suffixIcon: controller.searchQuery.value.isEmpty
              ? null
              : IconButton(
                  onPressed: controller.searchController.clear,
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.homeTextColor3,
                    size: 18,
                  ),
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF1E293B)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF1E293B)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Multi-Status Filter Ribbon
// ---------------------------------------------------------------------------

class _Filters extends StatelessWidget {
  const _Filters({required this.controller});

  final SupportTicketAdminController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        children: [
          for (final status in ['', ...SupportTicketAdminModel.statuses])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Obx(() {
                final isSelected =
                    controller.filterStatus.value.toLowerCase() ==
                    status.toLowerCase();
                final color = status.isEmpty
                    ? const Color(0xFF818CF8)
                    : SupportTicketAdminModel.statusColor(status);
                final label = status.isEmpty
                    ? 'All'
                    : SupportTicketAdminModel.label(status);
                final count = controller.countFor(status);

                return Material(
                  color: isSelected
                      ? color.withValues(alpha: 0.16)
                      : const Color(0xFF101725),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: () => controller.setFilter(status),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? color : const Color(0xFF1E293B),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (status.isNotEmpty) ...[
                            Icon(
                              SupportTicketAdminModel.statusIcon(status),
                              size: 13,
                              color: isSelected
                                  ? color
                                  : AppColors.homeTextColor3,
                            ),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            label,
                            style: TextStyle(
                              color: isSelected
                                  ? color
                                  : AppColors.homeTextColor2,
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withValues(alpha: 0.25)
                                  : const Color(0xFF090D13),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                color: isSelected
                                    ? color
                                    : AppColors.homeTextColor3,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status Badge Widget
// ---------------------------------------------------------------------------

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = SupportTicketAdminModel.statusColor(status);
    final label = SupportTicketAdminModel.label(status);
    final icon = SupportTicketAdminModel.statusIcon(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Elevated Smart Ticket Card
// ---------------------------------------------------------------------------

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.controller,
    required this.onManage,
  });

  final SupportTicketAdminModel ticket;
  final SupportTicketAdminController controller;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final statusColor = SupportTicketAdminModel.statusColor(ticket.status);
    final isOpen = ticket.status.toLowerCase() == 'open';
    final isInProgress = ticket.status.toLowerCase() == 'in progress';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOpen
              ? statusColor.withValues(alpha: 0.55)
              : isInProgress
              ? statusColor.withValues(alpha: 0.45)
              : const Color(0xFF1E293B),
          width: isOpen || isInProgress ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onManage,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Ticket ID squircle + Title + Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.confirmation_number_outlined,
                          size: 13,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '#${ticket.id}',
                          style: TextStyle(
                            color: AppColors.primaryColor,
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      ticket.title.isEmpty ? 'Untitled Ticket' : ticket.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(status: ticket.status),
                ],
              ),
              const SizedBox(height: 12),

              // User Info Strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF090D13),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.accentViolet.withValues(
                        alpha: 0.2,
                      ),
                      child: Text(
                        ticket.userName.isNotEmpty
                            ? ticket.userName[0].toUpperCase()
                            : 'U',
                        style: TextStyle(
                          color: AppColors.accentViolet,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  ticket.userName.isEmpty
                                      ? 'Unknown User'
                                      : ticket.userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.homeTextColor1,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              if (ticket.userType.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentViolet.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    _capitalize(ticket.userType),
                                    style: TextStyle(
                                      color: AppColors.accentViolet,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (ticket.userPhone.isNotEmpty ||
                              ticket.userEmail.isNotEmpty)
                            Text(
                              ticket.userPhone.isNotEmpty
                                  ? ticket.userPhone
                                  : ticket.userEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.homeTextColor3,
                                fontSize: 11.5,
                                fontFamily: ticket.userPhone.isNotEmpty
                                    ? 'monospace'
                                    : null,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (ticket.userPhone.isNotEmpty) ...[
                      InkWell(
                        onTap: () => controller.copyText(
                          ticket.userPhone,
                          'Phone number',
                        ),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: AppColors.homeTextColor3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => controller.makePhoneCall(ticket.userPhone),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            Icons.phone_in_talk_rounded,
                            size: 15,
                            color: const Color(0xFF38BDF8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => controller.openWhatsApp(ticket.userPhone),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            Icons.chat_bubble_rounded,
                            size: 15,
                            color: const Color(0xFF34D399),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Tags & Order Pill Strip
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (ticket.supportType.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF090D13),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF1E293B)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.label_outline_rounded,
                            size: 12,
                            color: AppColors.accentBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _capitalize(ticket.supportType),
                            style: TextStyle(
                              color: AppColors.accentBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (ticket.orderId.isNotEmpty)
                    InkWell(
                      onTap: () =>
                          controller.copyText(ticket.orderId, 'Order ID'),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF090D13),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF1E293B)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 12,
                              color: AppColors.golden,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Order #${ticket.orderId}',
                              style: TextStyle(
                                color: AppColors.golden,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (ticket.imageUrl.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentViolet.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.accentViolet.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 12,
                            color: AppColors.accentViolet,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Attachment',
                            style: TextStyle(
                              color: AppColors.accentViolet,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              // Description preview
              if (ticket.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D13),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Text(
                    ticket.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 10),

              // Footer: Date + Manage Action Button
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: AppColors.homeTextColor3,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(ticket.createdAt),
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Manage Ticket',
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 11,
                            color: AppColors.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Manage Sheet (StatelessWidget bound to SupportTicketAdminController)
// ---------------------------------------------------------------------------

Future<void> _showManageSheet(
  BuildContext context,
  SupportTicketAdminController controller,
  SupportTicketAdminModel ticket,
) {
  controller.prepareManage(ticket);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101725),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF1E293B), width: 1),
    ),
    builder: (_) => _ManageSheet(controller: controller),
  );
}

class _ManageSheet extends StatelessWidget {
  const _ManageSheet({required this.controller});

  final SupportTicketAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .92,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sheet Header
              Obx(() {
                final t = controller.managingTicket.value;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppColors.homeTextColor3.withValues(
                              alpha: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t == null ? 'Manage Ticket' : 'Ticket #${t.id}',
                              style: TextStyle(
                                color: AppColors.homeTextColor1,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(
                              Icons.close_rounded,
                              color: AppColors.homeTextColor2,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

              // Content Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                  child: Obx(() {
                    final t = controller.managingTicket.value;
                    if (t == null) return const SizedBox.shrink();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // User Inspection Card
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF090D13),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF1E293B)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppColors.accentViolet
                                        .withValues(alpha: 0.2),
                                    child: Text(
                                      t.userName.isNotEmpty
                                          ? t.userName[0].toUpperCase()
                                          : 'U',
                                      style: TextStyle(
                                        color: AppColors.accentViolet,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.userName.isEmpty
                                              ? 'Unknown User'
                                              : t.userName,
                                          style: TextStyle(
                                            color: AppColors.homeTextColor1,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        if (t.userEmail.isNotEmpty)
                                          Text(
                                            t.userEmail,
                                            style: TextStyle(
                                              color: AppColors.homeTextColor3,
                                              fontSize: 12,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (t.userType.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentViolet
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        _capitalize(t.userType),
                                        style: TextStyle(
                                          color: AppColors.accentViolet,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (t.userPhone.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Divider(
                                  color: const Color(0xFF1E293B),
                                  height: 1,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone_outlined,
                                      size: 14,
                                      color: AppColors.primaryColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      t.userPhone,
                                      style: TextStyle(
                                        color: AppColors.primaryColor,
                                        fontFamily: 'monospace',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFF38BDF8,
                                        ),
                                        side: BorderSide(
                                          color: const Color(
                                            0xFF38BDF8,
                                          ).withValues(alpha: 0.4),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: () =>
                                          controller.makePhoneCall(t.userPhone),
                                      icon: const Icon(
                                        Icons.phone_in_talk_rounded,
                                        size: 14,
                                      ),
                                      label: const Text(
                                        'Call',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFF34D399,
                                        ),
                                        side: BorderSide(
                                          color: const Color(
                                            0xFF34D399,
                                          ).withValues(alpha: 0.4),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: () =>
                                          controller.openWhatsApp(t.userPhone),
                                      icon: const Icon(
                                        Icons.chat_bubble_rounded,
                                        size: 14,
                                      ),
                                      label: const Text(
                                        'WhatsApp',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Ticket Scope Details
                        _SheetDetailRow(
                          label: 'Subject / Title',
                          value: t.title,
                        ),
                        _SheetDetailRow(
                          label: 'Support Type',
                          value: _capitalize(t.supportType),
                        ),
                        _SheetDetailRow(
                          label: 'Associated Order',
                          value: t.orderId.isEmpty ? 'None' : '#${t.orderId}',
                          trailing: t.orderId.isNotEmpty
                              ? InkWell(
                                  onTap: () => controller.copyText(
                                    t.orderId,
                                    'Order ID',
                                  ),
                                  child: Icon(
                                    Icons.copy_rounded,
                                    size: 14,
                                    color: AppColors.primaryColor,
                                  ),
                                )
                              : null,
                        ),
                        _SheetDetailRow(
                          label: 'Logged At',
                          value: _formatDate(t.createdAt),
                        ),
                        _SheetDetailRow(
                          label: 'Current Status',
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _StatusBadge(status: t.status),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Description Box
                        Text(
                          'ISSUE DESCRIPTION',
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF090D13),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF1E293B)),
                          ),
                          child: Text(
                            t.description.isEmpty
                                ? 'No description provided.'
                                : t.description,
                            style: TextStyle(
                              color: AppColors.homeTextColor1,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ),

                        // Attached Screenshot / Image
                        if (t.imageUrl.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            'ATTACHED SCREENSHOT',
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: GestureDetector(
                              onTap: () => controller.launchTicketUri(
                                Uri.parse(t.imageUrl),
                              ),
                              child: Stack(
                                children: [
                                  Image.network(
                                    t.imageUrl,
                                    height: 190,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      height: 80,
                                      color: const Color(0xFF090D13),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'Attachment preview could not be loaded.',
                                        style: TextStyle(
                                          color: AppColors.homeTextColor3,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.7,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.fullscreen_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'View Full Image',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        Divider(height: 28, color: const Color(0xFF1E293B)),

                        // Status Selection Matrix
                        Text(
                          'UPDATE STATUS',
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Obx(() {
                          final currentSelected =
                              controller.statusToUpdate.value;
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final s in SupportTicketAdminModel.statuses)
                                InkWell(
                                  onTap: () =>
                                      controller.statusToUpdate.value = s,
                                  borderRadius: BorderRadius.circular(10),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: currentSelected == s
                                          ? SupportTicketAdminModel.statusColor(
                                              s,
                                            ).withValues(alpha: 0.2)
                                          : const Color(0xFF090D13),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: currentSelected == s
                                            ? SupportTicketAdminModel.statusColor(
                                                s,
                                              )
                                            : const Color(0xFF1E293B),
                                        width: currentSelected == s ? 1.6 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          SupportTicketAdminModel.statusIcon(s),
                                          size: 14,
                                          color: currentSelected == s
                                              ? SupportTicketAdminModel.statusColor(
                                                  s,
                                                )
                                              : AppColors.homeTextColor3,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          SupportTicketAdminModel.label(s),
                                          style: TextStyle(
                                            color: currentSelected == s
                                                ? SupportTicketAdminModel.statusColor(
                                                    s,
                                                  )
                                                : AppColors.homeTextColor2,
                                            fontWeight: currentSelected == s
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }),

                        const SizedBox(height: 16),

                        // Admin Note Input
                        Text(
                          'ADMIN NOTE (OPTIONAL)',
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: controller.adminNoteController,
                          minLines: 3,
                          maxLines: 6,
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 13.5,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'Enter internal notes or resolution remarks…',
                            hintStyle: TextStyle(
                              color: AppColors.homeTextColor3.withValues(
                                alpha: 0.6,
                              ),
                              fontSize: 12.5,
                            ),
                            filled: true,
                            fillColor: const Color(0xFF090D13),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColors.primaryColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),

              // Bottom Save Changes Action
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                child: Obx(() {
                  final saving = controller.isSaving.value;
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          const Color(0xFF38BDF8),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: AppColors.textColorBlack,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              final ok = await controller.saveTicketStatus();
                              if (ok && context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                      icon: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.black,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 20,
                            ),
                      label: Text(
                        saving ? 'Saving Changes…' : 'Save Ticket Status',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetDetailRow extends StatelessWidget {
  const _SheetDetailRow({
    required this.label,
    this.value = '',
    this.child,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF1E293B), width: 0.8),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.homeTextColor3,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child:
                child ??
                Text(
                  value.isEmpty ? '—' : value,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

String _capitalize(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

/// `17 Nov 2026, 03:47 PM` in Asia/Dhaka.
String _formatDate(DateTime? value) {
  if (value == null) return '—';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final d = value.toUtc().add(const Duration(hours: 6));
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final period = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}, '
      '${hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} $period';
}
