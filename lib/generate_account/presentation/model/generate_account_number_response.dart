class GenerateAccountNumberResponse {
  const GenerateAccountNumberResponse({
    this.status = false,
    this.serverMessage,
    this.otpRequired = false,
    this.gateway = '',
    this.expiresAt,
    this.accountsGenerated = false,
    this.accounts = const [],
  });

  final bool status;
  final String? serverMessage;
  final bool otpRequired;
  final String gateway;
  final DateTime? expiresAt;
  final bool accountsGenerated;
  final List<AccountInfo> accounts;

  factory GenerateAccountNumberResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final fields = data is Map ? data : const {};
    final challenge =
        json['text_status'] == 'otp_required' ||
        fields['otp_required'] == true ||
        fields['otp_required'] == 1;
    final rows = data is List
        ? data
        : [
            for (final entry in fields.entries)
              if (int.tryParse(entry.key.toString()) != null) entry.value,
          ];
    return GenerateAccountNumberResponse(
      status: json['status'] == true || json['status'] == 1,
      serverMessage: json['server_message']?.toString(),
      otpRequired: challenge,
      gateway: fields['gateway']?.toString().trim() ?? '',
      expiresAt: DateTime.tryParse(
        fields['expires_at']?.toString() ?? '',
      )?.toLocal(),
      accountsGenerated: fields['accounts_generated'] == true,
      accounts: rows
          .whereType<Map<String, dynamic>>()
          .map(AccountInfo.fromJson)
          .where((a) => a.isUsable)
          .toList(),
    );
  }
}

class AccountInfo {
  const AccountInfo(
    this.bankName,
    this.accountNumber,
    this.customerName,
    this.paymentGateway,
  );

  final String bankName;
  final String accountNumber;
  final String customerName;
  final String paymentGateway;

  bool get isUsable =>
      bankName.isNotEmpty &&
      RegExp(r'^\d{10}$').hasMatch(accountNumber) &&
      accountNumber != '0000000000';

  factory AccountInfo.fromJson(Map<String, dynamic> json) => AccountInfo(
    json['bank_name']?.toString().trim() ?? '',
    json['account_number']?.toString().trim() ?? '',
    json['customer_name']?.toString().trim() ?? '',
    json['payment_gateway']?.toString().trim() ?? '',
  );

  Map<String, dynamic> toJson() => {
    'bank_name': bankName,
    'account_number': accountNumber,
    'customer_name': customerName,
    'payment_gateway': paymentGateway,
  };
}
