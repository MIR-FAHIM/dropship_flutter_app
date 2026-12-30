class DropshipperAdminModel {
  const DropshipperAdminModel({
    required this.id,
    required this.name,
    required this.businessName,
    required this.email,
    required this.phone,
    required this.address,
    required this.balance,
    required this.banned,
    required this.totalOrderCount,
    required this.createdAt,
    this.divisionId,
    this.districtId,
    this.upazilaId,
    this.referralCode,
    this.remainingUploads = 0,
    this.whatsappConsent = false,
    this.availableBalance = 0,
    this.pendingReserved = 0,
    this.totalCredit = 0,
    this.totalDebit = 0,
    this.hasLedger = false,
    this.productClicksCount = 0,
    this.lastProductClickAt = '',
    this.whatsapp = '',
    this.leadId,
    this.leadStatus = '',
    this.awaitingApproval = false,
  });

  /// `balance` is the ledger object
  /// `{total_credit, total_debit, net_balance, pending_reserved, available_balance}`;
  /// older responses sent a plain number (or `wallet_balance`).
  factory DropshipperAdminModel.fromJson(Map<String, dynamic> json) {
    final rawBalance = json['balance'];
    final ledger = rawBalance is Map
        ? Map<String, dynamic>.from(rawBalance)
        : const <String, dynamic>{};
    final net = ledger.isNotEmpty
        ? _double(ledger['net_balance'])
        : _double(rawBalance ?? json['wallet_balance']);
    return DropshipperAdminModel(
      availableBalance: _double(ledger['available_balance']),
      pendingReserved: _double(ledger['pending_reserved']),
      totalCredit: _double(ledger['total_credit']),
      totalDebit: _double(ledger['total_debit']),
      hasLedger: ledger.isNotEmpty,
      productClicksCount: _int(json['product_clicks_count']),
      lastProductClickAt: json['last_product_click_at']?.toString() ?? '',
      whatsapp: (json['whatsapp'] ?? json['mobile'])?.toString() ?? '',
      leadId: _nullableInt(json['lead_id']),
      leadStatus: json['lead_status']?.toString() ?? '',
      awaitingApproval: _bool(json['awaiting_approval']),
      balance: net,
      id: _int(json['id']),
      name: json['name']?.toString() ?? '',
      businessName: json['business_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      banned: _bool(json['banned']),
      totalOrderCount: _int(json['total_order_count']),
      createdAt: json['created_at']?.toString() ?? '',
      divisionId: _nullableInt(json['division_id']),
      districtId: _nullableInt(json['district_id']),
      upazilaId: _nullableInt(json['upazila_id']),
      referralCode: json['referral_code']?.toString(),
      remainingUploads: _int(json['remaining_uploads']),
      whatsappConsent: _bool(json['whatsapp_consent']),
    );
  }

  final int id;
  final String name;
  final String businessName;
  final String email;
  final String phone;
  final String address;
  final double balance;
  final bool banned;
  final int totalOrderCount;
  final String createdAt;
  final int? divisionId;
  final int? districtId;
  final int? upazilaId;
  final String? referralCode;
  final int remainingUploads;
  final bool whatsappConsent;

  /// Net ledger balance is [balance]; these are its parts.
  final double availableBalance;
  final double pendingReserved;
  final double totalCredit;
  final double totalDebit;
  final bool hasLedger;
  final int productClicksCount;
  final String lastProductClickAt;
  final String whatsapp;
  final int? leadId;
  final String leadStatus;

  /// Registered and never reviewed by an admin yet.
  final bool awaitingApproval;

  /// A new account that cannot sign in until an admin activates it.
  bool get isWaiting => banned && awaitingApproval;

  /// Phone to use for WhatsApp, same order as the web page.
  String get whatsappPhone => phone.isNotEmpty ? phone : whatsapp;

  /// Copy with a new ban state, keeping everything else, after a status change.
  DropshipperAdminModel copyWithBanned(bool value) => DropshipperAdminModel(
    id: id,
    name: name,
    businessName: businessName,
    email: email,
    phone: phone,
    address: address,
    balance: balance,
    banned: value,
    totalOrderCount: totalOrderCount,
    createdAt: createdAt,
    divisionId: divisionId,
    districtId: districtId,
    upazilaId: upazilaId,
    referralCode: referralCode,
    remainingUploads: remainingUploads,
    whatsappConsent: whatsappConsent,
    availableBalance: availableBalance,
    pendingReserved: pendingReserved,
    totalCredit: totalCredit,
    totalDebit: totalDebit,
    hasLedger: hasLedger,
    productClicksCount: productClicksCount,
    lastProductClickAt: lastProductClickAt,
    whatsapp: whatsapp,
    leadId: leadId,
    leadStatus: leadStatus,
    // The server also ends the waiting once an account is activated.
    awaitingApproval: value && awaitingApproval,
  );
}

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

int? _nullableInt(dynamic value) => value == null
    ? null
    : (value is num ? value.toInt() : int.tryParse('$value'));

double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

bool _bool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  return value?.toString() == '1' || value?.toString().toLowerCase() == 'true';
}
