import 'package:flutter/material.dart';

import 'lead_admin_model.dart';

/// Lead from the dropshipper's /app/ecommerce-website page
/// (GET /ecommerce-website-leads).
class EcommerceLeadAdminModel {
  const EcommerceLeadAdminModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.userEmail,
    required this.leadType,
    required this.message,
    required this.adminNote,
    required this.status,
    required this.contactedByName,
    required this.createdAt,
  });

  factory EcommerceLeadAdminModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : const <String, dynamic>{};
    final contactedBy = json['contacted_by'] is Map
        ? Map<String, dynamic>.from(json['contacted_by'] as Map)
        : const <String, dynamic>{};
    final status = json['status']?.toString() ?? '';
    return EcommerceLeadAdminModel(
      id: _int(json['id']),
      userId: _int(user['id'] ?? json['user_id']),
      userName: user['name']?.toString() ?? '',
      userPhone: user['phone']?.toString() ?? '',
      userEmail: user['email']?.toString() ?? '',
      leadType: json['lead_type']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      adminNote: json['admin_note']?.toString() ?? '',
      status: status.isEmpty ? 'new' : status,
      contactedByName: contactedBy['name']?.toString() ?? '',
      createdAt: parseLeadDate(json['created_at']?.toString()),
    );
  }

  final int id;
  final int userId;
  final String userName;
  final String userPhone;
  final String userEmail;
  final String leadType;
  final String message;
  final String adminNote;
  final String status;
  final String contactedByName;
  final DateTime? createdAt;
}

class EcommerceLeadOptions {
  EcommerceLeadOptions._();

  /// Same tabs and labels as the web page.
  static const statusTabs = <(String, String)>[
    ('', 'সব'),
    ('new', 'নতুন'),
    ('contacted', 'যোগাযোগ হয়েছে'),
    ('closed', 'বন্ধ'),
  ];

  static const statuses = <LeadOption>[
    LeadOption('new', 'নতুন', fill: Color(0xFFFEF9C3), text: Color(0xFFA16207)),
    LeadOption(
      'contacted',
      'যোগাযোগ হয়েছে',
      fill: Color(0xFFDCFCE7),
      text: Color(0xFF15803D),
    ),
    LeadOption(
      'closed',
      'বন্ধ',
      fill: Color(0xFFF3F4F6),
      text: Color(0xFF4B5563),
    ),
  ];

  static const types = <String, (String, IconData, Color, Color)>{
    'interested_later': (
      'আগ্রহী — পরে কথা বলবেন',
      Icons.thumb_up_alt_outlined,
      Color(0xFFF0FDFA),
      Color(0xFF0D9488),
    ),
    'question': (
      'প্রশ্ন করেছেন',
      Icons.help_outline_rounded,
      Color(0xFFEEF2FF),
      Color(0xFF4F46E5),
    ),
    'show_packages': (
      'প্যাকেজ দেখতে চান',
      Icons.rocket_launch_outlined,
      Color(0xFFFFFBEB),
      Color(0xFFD97706),
    ),
  };
}

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
