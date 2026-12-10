import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../api_providers/api_manager.dart';
import '../../../../common/Color.dart';
import '../../../../services/auth_service.dart';
import '../model/order_details_admin_model.dart';
import '../repository/order_details_admin_repository.dart';

class OrderDetailsAdminController extends GetxController {
  OrderDetailsAdminController({
    required OrderDetailsAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  final OrderDetailsAdminRepository _repository;
  final AuthService _authService;

  final orderDetails = Rxn<OrderDetailsAdminModel>();
  final isLoading = false.obs;
  final errorMessage = RxnString();
  int? orderId;

  @override
  void onInit() {
    super.onInit();
    orderId = _parseOrderId(Get.arguments);
    if (orderId == null) {
      errorMessage.value = 'A valid order ID was not provided.';
      return;
    }
    loadOrderDetails();
  }

  Future<void> loadOrderDetails() async {
    final id = orderId;
    final token = _authService.currentUser.value.token;
    if (id == null) {
      errorMessage.value = 'A valid order ID was not provided.';
      return;
    }
    if (token == null || token.isEmpty) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await _repository.getOrderDetails(id, token);
      if (response is! Map) {
        throw const FormatException('Unexpected order details response.');
      }
      final responseJson = Map<String, dynamic>.from(response);
      if (responseJson['status'] != 'success') {
        errorMessage.value =
            responseJson['message']?.toString() ?? 'Unable to load order.';
        return;
      }
      final data = responseJson['data'];
      if (data is! Map) {
        throw const FormatException('Order details are missing.');
      }
      orderDetails.value = OrderDetailsAdminModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void copyText(String text, String label) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    Clipboard.setData(ClipboardData(text: trimmed));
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
        '$label: "$trimmed"',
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

  void copyOrderSummary() {
    final order = orderDetails.value;
    if (order == null) return;

    final itemsText = order.items
        .map(
          (i) =>
              '  • ${i.productName} × ${i.quantity} = ৳${i.lineTotal.toStringAsFixed(2)}',
        )
        .join('\n');

    final summary =
        '''
Dropship Order #${order.orderNumber.isNotEmpty ? order.orderNumber : order.id}
---------------------------------
Status: ${order.statusName} (${order.paymentStatus})
Date: ${order.createdAt}
Customer: ${order.customerName} (${order.customerPhone})
Address: ${order.shippingAddress}
Total: ৳${order.total.toStringAsFixed(2)}
Dropshipper Profit: ৳${order.resellerProfit.toStringAsFixed(2)}
Advance Paid: ৳${order.advanceAmount.toStringAsFixed(2)}
Remaining COD: ৳${order.remainingCod.toStringAsFixed(2)}
Items:
$itemsText
''';

    copyText(summary.trim(), 'Order Summary');
  }

  Future<void> makePhoneCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) return;
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> openWhatsApp(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.isEmpty) return;
    final uri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  int? _parseOrderId(dynamic argument) {
    if (argument is int) return argument;
    if (argument is num) return argument.toInt();
    if (argument is Map) {
      final id = argument['id'] ?? argument['orderId'];
      if (id is num) return id.toInt();
      return int.tryParse(id?.toString() ?? '');
    }
    return int.tryParse(argument?.toString() ?? '');
  }

  factory OrderDetailsAdminController.create() {
    return OrderDetailsAdminController(
      repository: OrderDetailsAdminRepository(APIManager()),
      authService: Get.find<AuthService>(),
    );
  }
}
