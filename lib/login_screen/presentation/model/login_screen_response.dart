// ignore_for_file: avoid_print

class LoginScreenResponse {
  final String? serverMessage;
  final bool? status;
  final Data? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  LoginScreenResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  LoginScreenResponse copyWith({
    String? serverMessage,
    bool? status,
    Data? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => LoginScreenResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory LoginScreenResponse.fromJson(Map<String, dynamic> json) =>
      LoginScreenResponse(
        serverMessage: json["server_message"]?.toString(),
        status: _parseBool(json["status"]), // Fixed: safe boolean parsing
        data: json["data"] is Map<String, dynamic>
            ? Data.fromJson(json["data"])
            : null,
        dataResult: json["data_result"] == null
            ? []
            : List<dynamic>.from(json["data_result"]!.map((x) => x)),
        errorData: json["error_data"] == null
            ? []
            : List<dynamic>.from(json["error_data"]!.map((x) => x)),
        textStatus: json["text_status"]?.toString(),
        error: json["error"],
      );

  // Helper method to safely parse boolean values
  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
    "server_message": serverMessage,
    "status": status,
    "data": data?.toJson(),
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

class Data {
  final int? status;
  final DateTime? timeTag;
  final String? userType;
  final bool restrictedPushOnly;
  final String? apiKey;
  final String? displayManualBank;
  final String? checkPhoneActivation;
  final String? confirmPhoneNumber;
  final String? hasAtmGateway;
  final String? supportPhoneNumber;
  final String? whatsappPhoneNumber;
  final String? confirmUserId;
  final bool? missingAutoWallet;
  final List<dynamic>? userAutoWalletAccount;
  final String? username;
  final String? email;
  final String? fullname;
  final String? referralCode;
  final int? totalReferral;
  final String? loginNotification;
  final List<dynamic>? faq;
  final String? termsCondition;
  final String? privacy;
  final Kyc? kyc;
  final Prices? prices;
  final int? connectedWebsites;
  final int? totalAmountSpentThisMonth;
  final List<dynamic>? recentActivities;
  final String? walletBalance;

  Data({
    this.status,
    this.timeTag,
    this.userType,
    this.restrictedPushOnly = false,
    this.apiKey,
    this.displayManualBank,
    this.checkPhoneActivation,
    this.confirmPhoneNumber,
    this.hasAtmGateway,
    this.supportPhoneNumber,
    this.whatsappPhoneNumber,
    this.confirmUserId,
    this.missingAutoWallet,
    this.userAutoWalletAccount,
    this.username,
    this.email,
    this.fullname,
    this.referralCode,
    this.totalReferral,
    this.loginNotification,
    this.faq,
    this.termsCondition,
    this.privacy,
    this.kyc,
    this.prices,
    this.connectedWebsites,
    this.totalAmountSpentThisMonth,
    this.recentActivities,
    this.walletBalance,
  });

  Data copyWith({
    int? status,
    DateTime? timeTag,
    String? userType,
    String? apiKey,
    String? displayManualBank,
    String? checkPhoneActivation,
    String? confirmPhoneNumber,
    String? hasAtmGateway,
    String? supportPhoneNumber,
    String? whatsappPhoneNumber,
    String? confirmUserId,
    bool? missingAutoWallet,
    List<dynamic>? userAutoWalletAccount,
    String? username,
    String? email,
    String? fullname,
    String? referralCode,
    int? totalReferral,
    String? loginNotification,
    List<dynamic>? faq,
    String? termsCondition,
    String? privacy,
    Kyc? kyc,
    Prices? prices,
    int? connectedWebsites,
    int? totalAmountSpentThisMonth,
    List<dynamic>? recentActivities,
    String? walletBalance,
  }) => Data(
    status: status ?? this.status,
    timeTag: timeTag ?? this.timeTag,
    userType: userType ?? this.userType,
    restrictedPushOnly: restrictedPushOnly,
    apiKey: apiKey ?? this.apiKey,
    displayManualBank: displayManualBank ?? this.displayManualBank,
    checkPhoneActivation: checkPhoneActivation ?? this.checkPhoneActivation,
    confirmPhoneNumber: confirmPhoneNumber ?? this.confirmPhoneNumber,
    hasAtmGateway: hasAtmGateway ?? this.hasAtmGateway,
    supportPhoneNumber: supportPhoneNumber ?? this.supportPhoneNumber,
    whatsappPhoneNumber: whatsappPhoneNumber ?? this.whatsappPhoneNumber,
    confirmUserId: confirmUserId ?? this.confirmUserId,
    missingAutoWallet: missingAutoWallet ?? this.missingAutoWallet,
    userAutoWalletAccount: userAutoWalletAccount ?? this.userAutoWalletAccount,
    username: username ?? this.username,
    email: email ?? this.email,
    fullname: fullname ?? this.fullname,
    referralCode: referralCode ?? this.referralCode,
    totalReferral: totalReferral ?? this.totalReferral,
    loginNotification: loginNotification ?? this.loginNotification,
    faq: faq ?? this.faq,
    termsCondition: termsCondition ?? this.termsCondition,
    privacy: privacy ?? this.privacy,
    kyc: kyc ?? this.kyc,
    prices: prices ?? this.prices,
    connectedWebsites: connectedWebsites ?? this.connectedWebsites,
    totalAmountSpentThisMonth:
        totalAmountSpentThisMonth ?? this.totalAmountSpentThisMonth,
    recentActivities: recentActivities ?? this.recentActivities,
    walletBalance: walletBalance ?? this.walletBalance,
  );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    status: _parseToInt(json["status"]), // Fixed: safe int parsing
    timeTag: json["time_tag"] == null
        ? null
        : _parseDateTime(json["time_tag"]), // Fixed: safe DateTime parsing
    restrictedPushOnly:
        _parseBool(json['is_restricted_push_only']) == true ||
        json['user_type'] == 'team_member',
    userType: _parseToString(json["user_type"]), // Fixed: safe string parsing
    apiKey: _parseToString(json["api_key"]), // Fixed: safe string parsing
    displayManualBank: json["display_manual_bank"]?.toString(),
    checkPhoneActivation: json["check_phone_activation"]?.toString(),
    confirmPhoneNumber: json["confirm_phone_number"]?.toString(),
    hasAtmGateway: json["has_atm_gateway"]?.toString(),
    supportPhoneNumber: json["support_phone_number"]?.toString(),
    whatsappPhoneNumber: json["whatsapp_phone_number"]?.toString(),
    confirmUserId: json["confirm_user_id"]?.toString(),
    missingAutoWallet: _parseBool(json["missing_auto_wallet"]),
    userAutoWalletAccount: json["user_auto_wallet_account"] == null
        ? []
        : List<dynamic>.from(json["user_auto_wallet_account"]!.map((x) => x)),
    username: json["username"]?.toString(),
    email: json["email"]?.toString(),
    fullname: json["fullname"]?.toString(),
    referralCode: json["referral_code"]?.toString(),
    totalReferral: _parseToInt(json["total_referral"]),
    loginNotification: json["login_notification"]?.toString(),
    faq: json["faq"] == null
        ? []
        : List<dynamic>.from(json["faq"]!.map((x) => x)),
    termsCondition: json["terms_condition"]?.toString(),
    privacy: json["privacy"]?.toString(),
    kyc: json["kyc"] == null ? null : Kyc.fromJson(json["kyc"]),
    prices: json["prices"] == null ? null : Prices.fromJson(json["prices"]),
    connectedWebsites: _parseToInt(json["connected_websites"]),
    totalAmountSpentThisMonth: _parseToInt(
      json["total_amount_spent_this_month"],
    ),
    recentActivities: json["recent_activities"] == null
        ? []
        : List<dynamic>.from(json["recent_activities"]!.map((x) => x)),
    walletBalance: json["wallet_balance"]?.toString(),
  );

  // Helper methods for safe type conversion
  static int? _parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static String? _parseToString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    try {
      if (value is String) {
        return DateTime.parse(value);
      }
      return null;
    } catch (e) {
      print('Error parsing DateTime: $e');
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
    "status": status,
    "time_tag": timeTag?.toIso8601String(),
    "user_type": userType,
    "is_restricted_push_only": restrictedPushOnly,
    "api_key": apiKey,
    "display_manual_bank": displayManualBank,
    "check_phone_activation": checkPhoneActivation,
    "confirm_phone_number": confirmPhoneNumber,
    "has_atm_gateway": hasAtmGateway,
    "support_phone_number": supportPhoneNumber,
    "whatsapp_phone_number": whatsappPhoneNumber,
    "confirm_user_id": confirmUserId,
    "missing_auto_wallet": missingAutoWallet,
    "user_auto_wallet_account": userAutoWalletAccount == null
        ? []
        : List<dynamic>.from(userAutoWalletAccount!.map((x) => x)),
    "username": username,
    "email": email,
    "fullname": fullname,
    "referral_code": referralCode,
    "total_referral": totalReferral,
    "login_notification": loginNotification,
    "faq": faq == null ? [] : List<dynamic>.from(faq!.map((x) => x)),
    "terms_condition": termsCondition,
    "privacy": privacy,
    "kyc": kyc?.toJson(),
    "prices": prices?.toJson(),
    "connected_websites": connectedWebsites,
    "total_amount_spent_this_month": totalAmountSpentThisMonth,
    "recent_activities": recentActivities == null
        ? []
        : List<dynamic>.from(recentActivities!.map((x) => x)),
    "wallet_balance": walletBalance,
  };
}

class Kyc {
  final String? availability;
  final String? verifier;
  final String? isNinVerified;
  final String? isBvnVerified;

  Kyc({
    this.availability,
    this.verifier,
    this.isNinVerified,
    this.isBvnVerified,
  });

  Kyc copyWith({
    String? availability,
    String? verifier,
    String? isNinVerified,
    String? isBvnVerified,
  }) => Kyc(
    availability: availability ?? this.availability,
    verifier: verifier ?? this.verifier,
    isNinVerified: isNinVerified ?? this.isNinVerified,
    isBvnVerified: isBvnVerified ?? this.isBvnVerified,
  );

  factory Kyc.fromJson(Map<String, dynamic> json) => Kyc(
    availability: json["availability"]?.toString(),
    verifier: json["verifier"]?.toString(),
    isNinVerified: json["is_nin_verified"]?.toString(),
    isBvnVerified: json["is_bvn_verified"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "availability": availability,
    "verifier": verifier,
    "is_nin_verified": isNinVerified,
    "is_bvn_verified": isBvnVerified,
  };
}

class Prices {
  final dynamic smsPrice;
  final dynamic voicePrice;

  Prices({this.smsPrice, this.voicePrice});

  Prices copyWith({dynamic smsPrice, dynamic voicePrice}) => Prices(
    smsPrice: smsPrice ?? this.smsPrice,
    voicePrice: voicePrice ?? this.voicePrice,
  );

  factory Prices.fromJson(Map<String, dynamic> json) =>
      Prices(smsPrice: json["sms_price"], voicePrice: json["voice_price"]);

  Map<String, dynamic> toJson() => {
    "sms_price": smsPrice,
    "voice_price": voicePrice,
  };
}
