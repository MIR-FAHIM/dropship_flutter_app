import 'package:flutter/material.dart';

import '../../../../api_providers/api_url.dart';

/// A support ticket from GET /support-tickets/all
/// (`SupportTicket::with(['user', 'image'])`).
class SupportTicketAdminModel {
  const SupportTicketAdminModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.userType,
    required this.orderId,
    required this.supportType,
    required this.title,
    required this.description,
    required this.status,
    required this.adminNote,
    required this.imageUrl,
    required this.createdAt,
  });

  factory SupportTicketAdminModel.fromJson(Map<String, dynamic> json) {
    final user = _map(json['user']);
    final image = _map(json['image']);
    return SupportTicketAdminModel(
      id: _int(json['id']),
      userId: _int(user['id'] ?? json['user_id']),
      userName: _string(user['name']),
      userEmail: _string(user['email']),
      userPhone: _string(user['phone']),
      userType: _string(user['user_type']),
      orderId: _string(json['order_id']),
      supportType: _string(json['support_type']),
      title: _string(json['title']),
      description: _string(json['description']),
      status: _string(json['status']).isEmpty
          ? 'open'
          : _string(json['status']),
      adminNote: _string(json['admin_note']),
      imageUrl: _imageUrl(image),
      createdAt: DateTime.tryParse(_string(json['created_at']))?.toUtc(),
    );
  }

  final int id;
  final int userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final String userType;
  final String orderId;
  final String supportType;
  final String title;
  final String description;
  final String status;
  final String adminNote;
  final String imageUrl;
  final DateTime? createdAt;

  /// Same values the web uses (statuses are stored lower-case with a space).
  static const statuses = ['open', 'in progress', 'resolved', 'closed'];

  static String label(String status) =>
      status.isEmpty ? status : status[0].toUpperCase() + status.substring(1);

  /// Vibrant cyber status color.
  static Color statusColor(String status) => switch (status.toLowerCase()) {
    'open' => const Color(0xFFFBBF24), // Electric Amber
    'in progress' => const Color(0xFF38BDF8), // Sky Blue / Cyan
    'resolved' => const Color(0xFF34D399), // Neon Emerald
    'closed' => const Color(0xFF94A3B8), // Slate
    _ => const Color(0xFF818CF8), // Indigo
  };

  /// Status icon.
  static IconData statusIcon(String status) => switch (status.toLowerCase()) {
    'open' => Icons.error_outline_rounded,
    'in progress' => Icons.autorenew_rounded,
    'resolved' => Icons.check_circle_rounded,
    'closed' => Icons.lock_outline_rounded,
    _ => Icons.confirmation_number_outlined,
  };

  /// Dark theme cyber badge colours: glowing translucent fill, bright text.
  static (Color, Color) colors(String status) {
    final color = statusColor(status);
    return (color.withValues(alpha: 0.14), color);
  }
}

/// Upload: `external_link`, else `<origin>/storage/app/public/<file_name>`.
String _imageUrl(Map<String, dynamic> image) {
  final external = _string(image['external_link']);
  if (external.isNotEmpty) return external;
  final file = _string(image['file_name']);
  if (file.isEmpty) return '';
  if (file.startsWith('http')) return file;
  return '${Uri.parse(ApiClient.baseUrl).origin}/storage/app/public/'
      '${file.replaceFirst(RegExp(r'^/+'), '')}';
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

String _string(dynamic value) => value?.toString() ?? '';

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
