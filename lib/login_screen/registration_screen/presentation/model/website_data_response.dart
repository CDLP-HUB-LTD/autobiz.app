// ignore_for_file: unnecessary_this

class WebsiteDataResponse {
  final String? serverMessage;
  final bool? status;
  final WebData? getWebsiteData;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  WebsiteDataResponse({
    this.serverMessage,
    this.status,
    this.getWebsiteData,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  WebsiteDataResponse copyWith({
    String? serverMessage,
    bool? status,
    WebData? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => WebsiteDataResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    getWebsiteData: data ?? this.getWebsiteData,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory WebsiteDataResponse.fromJson(Map<String, dynamic> json) =>
      WebsiteDataResponse(
        serverMessage: json["server_message"],
        status: json["status"],
        getWebsiteData: json["data"] == null
            ? null
            : WebData.fromJson(json["data"]),
        dataResult: json["data_result"] == null
            ? []
            : List<dynamic>.from(json["data_result"]!.map((x) => x)),
        errorData: json["error_data"] == null
            ? []
            : List<dynamic>.from(json["error_data"]!.map((x) => x)),
        textStatus: json["text_status"],
        error: json["error"],
      );

  Map<String, dynamic> toJson() => {
    "server_message": serverMessage,
    "status": status,
    "data": getWebsiteData?.toJson(),
    "data_result": dataResult == null
        ? []
        : List<dynamic>.from(dataResult!.map((x) => x)),
    "error_data": errorData == null
        ? []
        : List<dynamic>.from(errorData!.map((x) => x)),
    "text_status": textStatus,
    "error": error,
  };
}

class WebData {
  final String? whatsappGroupLink;
  final String? adminOption;
  final String? kycOption;
  final String? verificationDisplay;
  final String? tawkTo;
  final String? websiteNumber;
  final String? websiteWhatsappNumber;
  final String? websiteEmail;
  final String? kycPaymentStatus;
  final String? allowOtpReg;
  final String? allowEmailVerification;
  final String? websiteAddress;
  final String? trueResponse;

  WebData({
    this.whatsappGroupLink,
    this.adminOption,
    this.kycOption,
    this.verificationDisplay,
    this.tawkTo,
    this.websiteNumber,
    this.websiteWhatsappNumber,
    this.websiteEmail,
    this.kycPaymentStatus,
    this.allowOtpReg,
    this.allowEmailVerification,
    this.websiteAddress,
    this.trueResponse,
  });

  WebData copyWith({
    String? whatsappGroupLink,
    String? adminOption,
    String? kycOption,
    String? verificationDisplay,
    String? tawkTo,
    String? websiteNumber,
    String? websiteWhatsappNumber,
    String? websiteEmail,
    String? kycPaymentStatus,
    String? allowOtpReg,
    String? allowEmailVerification,
    String? websiteAddress,
    String? trueResponse,
  }) => WebData(
    whatsappGroupLink: whatsappGroupLink ?? this.whatsappGroupLink,
    adminOption: adminOption ?? this.adminOption,
    kycOption: kycOption ?? this.kycOption,
    verificationDisplay: verificationDisplay ?? this.verificationDisplay,
    tawkTo: tawkTo ?? this.tawkTo,
    websiteNumber: websiteNumber ?? this.websiteNumber,
    websiteWhatsappNumber: websiteWhatsappNumber ?? this.websiteWhatsappNumber,
    websiteEmail: websiteEmail ?? this.websiteEmail,
    kycPaymentStatus: kycPaymentStatus ?? this.kycPaymentStatus,
    allowOtpReg: allowOtpReg ?? this.allowOtpReg,
    allowEmailVerification:
        allowEmailVerification ?? this.allowEmailVerification,
    websiteAddress: websiteAddress ?? this.websiteAddress,
    trueResponse: trueResponse ?? this.trueResponse,
  );

  factory WebData.fromJson(Map<String, dynamic> json) => WebData(
    whatsappGroupLink: json["whatsapp_group_link"],
    adminOption: json["admin_option"],
    kycOption: json["kyc_option"],
    verificationDisplay: json["verification_display"],
    tawkTo: json["tawk_to"],
    websiteNumber: json["website_number"],
    websiteWhatsappNumber: json["website_whatsapp_number"],
    websiteEmail: json["website_email"],
    kycPaymentStatus: json["kyc_payment_status"],
    allowOtpReg: json["allow_otp_reg"],
    allowEmailVerification: json["allow_email_verification"],
    websiteAddress: json["website_address"],
    trueResponse: json["true_response"],
  );

  Map<String, dynamic> toJson() => {
    "whatsapp_group_link": whatsappGroupLink,
    "admin_option": adminOption,
    "kyc_option": kycOption,
    "verification_display": verificationDisplay,
    "tawk_to": tawkTo,
    "website_number": websiteNumber,
    "website_whatsapp_number": websiteWhatsappNumber,
    "website_email": websiteEmail,
    "kyc_payment_status": kycPaymentStatus,
    "allow_otp_reg": allowOtpReg,
    "allow_email_verification": allowEmailVerification,
    "website_address": websiteAddress,
    "true_response": trueResponse,
  };
}
