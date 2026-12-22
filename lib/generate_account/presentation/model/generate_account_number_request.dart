class GenerateAccountNumberRequest {
  const GenerateAccountNumberRequest.generate() : gateway = '', otp = '';
  const GenerateAccountNumberRequest.verify({
    required this.gateway,
    required this.otp,
  });

  final String gateway;
  final String otp;

  Map<String, dynamic> toJson() => {
    'process': 'au_mobile_kyc',
    if (gateway.isEmpty) ...{
      'cmd': 'process_account_number',
      'supports_account_otp': 1,
    } else ...{
      'cmd': 'verify_account_otp',
      'gateway': gateway,
      'otp': otp,
    },
  };
}
