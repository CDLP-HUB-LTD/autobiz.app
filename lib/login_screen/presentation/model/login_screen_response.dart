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
        status: json["status"] as bool?,
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        dataResult: json["data_result"] == null
            ? []
            : List<dynamic>.from(json["data_result"]!.map((x) => x)),
        errorData: json["error_data"] == null
            ? []
            : List<dynamic>.from(json["error_data"]!.map((x) => x)),
        textStatus: json["text_status"]?.toString(),
        error: json["error"],
      );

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
  final String? apiKey;
  final String? displayManualBank;
  final String? checkPhoneActivation;
  final String? confirmPhoneNumber;
  final String? hasAtmGateway;
  final String? supportPhoneNumber;
  final String? whatsappPhoneNumber;
  final String? confirmUserId;
  final bool? missingAutoWallet;
  final List<UserAutoWalletAccount>? userAutoWalletAccount;
  final String? username;
  final String? email;
  final String? fullname;
  final String? referralCode;
  final int? totalReferral;
  final UserSettings? userSettings;
  final String? loginNotification;
  final List<dynamic>? faq;
  final String? termsCondition;
  final String? privacy;
  final Kyc? kyc;
  final Prices? prices;
  final WebsiteData? websiteData;
  final int? connectedWebsites;
  final int? totalAmountSpentThisMonth;
  final List<dynamic>? recentActivities;

  Data({
    this.status,
    this.timeTag,
    this.userType,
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
    this.userSettings,
    this.loginNotification,
    this.faq,
    this.termsCondition,
    this.privacy,
    this.kyc,
    this.prices,
    this.websiteData,
    this.connectedWebsites,
    this.totalAmountSpentThisMonth,
    this.recentActivities,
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
    List<UserAutoWalletAccount>? userAutoWalletAccount,
    String? username,
    String? email,
    String? fullname,
    String? referralCode,
    int? totalReferral,
    UserSettings? userSettings,
    String? loginNotification,
    List<dynamic>? faq,
    String? termsCondition,
    String? privacy,
    Kyc? kyc,
    Prices? prices,
    WebsiteData? websiteData,
    int? connectedWebsites,
    int? totalAmountSpentThisMonth,
    List<dynamic>? recentActivities,
  }) => Data(
    status: status ?? this.status,
    timeTag: timeTag ?? this.timeTag,
    userType: userType ?? this.userType,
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
    userSettings: userSettings ?? this.userSettings,
    loginNotification: loginNotification ?? this.loginNotification,
    faq: faq ?? this.faq,
    termsCondition: termsCondition ?? this.termsCondition,
    privacy: privacy ?? this.privacy,
    kyc: kyc ?? this.kyc,
    prices: prices ?? this.prices,
    websiteData: websiteData ?? this.websiteData,
    connectedWebsites: connectedWebsites ?? this.connectedWebsites,
    totalAmountSpentThisMonth:
        totalAmountSpentThisMonth ?? this.totalAmountSpentThisMonth,
    recentActivities: recentActivities ?? this.recentActivities,
  );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    status: json["status"] as int?,
    timeTag: json["time_tag"] == null || json["time_tag"] == ""
        ? null
        : DateTime.tryParse(json["time_tag"].toString()),
    userType: json["user_type"]?.toString(),
    apiKey: json["api_key"]?.toString(),
    displayManualBank: json["display_manual_bank"]?.toString(),
    checkPhoneActivation: json["check_phone_activation"]?.toString(),
    confirmPhoneNumber: json["confirm_phone_number"]?.toString(),
    hasAtmGateway: json["has_atm_gateway"]?.toString(),
    supportPhoneNumber: json["support_phone_number"]?.toString(),
    whatsappPhoneNumber: json["whatsapp_phone_number"]?.toString(),
    confirmUserId: json["confirm_user_id"]?.toString(),
    missingAutoWallet: json["missing_auto_wallet"] as bool?,
    userAutoWalletAccount: json["user_auto_wallet_account"] == null
        ? []
        : List<UserAutoWalletAccount>.from(
            json["user_auto_wallet_account"]!.map(
              (x) => UserAutoWalletAccount.fromJson(x),
            ),
          ),
    username: json["username"]?.toString(),
    email: json["email"]?.toString(),
    fullname: json["fullname"]?.toString(),
    referralCode: json["referral_code"]?.toString(),
    totalReferral: json["total_referral"] as int?,
    userSettings: json["user_settings"] == null
        ? null
        : UserSettings.fromJson(json["user_settings"]),
    loginNotification: json["login_notification"]?.toString(),
    faq: json["faq"] == null
        ? []
        : List<dynamic>.from(json["faq"]!.map((x) => x)),
    termsCondition: json["terms_condition"]?.toString(),
    privacy: json["privacy"]?.toString(),
    kyc: json["kyc"] == null ? null : Kyc.fromJson(json["kyc"]),
    prices: json["prices"] == null ? null : Prices.fromJson(json["prices"]),
    websiteData: json["website_data"] == null
        ? null
        : WebsiteData.fromJson(json["website_data"]),
    connectedWebsites: json["connected_websites"] as int?,
    totalAmountSpentThisMonth: json["total_amount_spent_this_month"] as int?,
    recentActivities: json["recent_activities"] == null
        ? []
        : List<dynamic>.from(json["recent_activities"]!.map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "time_tag": timeTag?.toIso8601String(),
    "user_type": userType,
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
        : List<dynamic>.from(userAutoWalletAccount!.map((x) => x.toJson())),
    "username": username,
    "email": email,
    "fullname": fullname,
    "referral_code": referralCode,
    "total_referral": totalReferral,
    "user_settings": userSettings?.toJson(),
    "login_notification": loginNotification,
    "faq": faq == null ? [] : List<dynamic>.from(faq!.map((x) => x)),
    "terms_condition": termsCondition,
    "privacy": privacy,
    "kyc": kyc?.toJson(),
    "prices": prices?.toJson(),
    "website_data": websiteData?.toJson(),
    "connected_websites": connectedWebsites,
    "total_amount_spent_this_month": totalAmountSpentThisMonth,
    "recent_activities": recentActivities == null
        ? []
        : List<dynamic>.from(recentActivities!.map((x) => x)),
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
  final String? voicePrice;

  Prices({this.smsPrice, this.voicePrice});

  Prices copyWith({dynamic smsPrice, String? voicePrice}) => Prices(
    smsPrice: smsPrice ?? this.smsPrice,
    voicePrice: voicePrice ?? this.voicePrice,
  );

  factory Prices.fromJson(Map<String, dynamic> json) => Prices(
    smsPrice: json["sms_price"],
    voicePrice: json["voice_price"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "sms_price": smsPrice,
    "voice_price": voicePrice,
  };
}

class UserAutoWalletAccount {
  final String? bankName;
  final String? accountNumber;
  final String? customerName;
  final String? paymentGateway;

  UserAutoWalletAccount({
    this.bankName,
    this.accountNumber,
    this.customerName,
    this.paymentGateway,
  });

  UserAutoWalletAccount copyWith({
    String? bankName,
    String? accountNumber,
    String? customerName,
    String? paymentGateway,
  }) => UserAutoWalletAccount(
    bankName: bankName ?? this.bankName,
    accountNumber: accountNumber ?? this.accountNumber,
    customerName: customerName ?? this.customerName,
    paymentGateway: paymentGateway ?? this.paymentGateway,
  );

  factory UserAutoWalletAccount.fromJson(Map<String, dynamic> json) =>
      UserAutoWalletAccount(
        bankName: json["bank_name"]?.toString(),
        accountNumber: json["account_number"]?.toString(),
        customerName: json["customer_name"]?.toString(),
        paymentGateway: json["payment_gateway"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
    "bank_name": bankName,
    "account_number": accountNumber,
    "customer_name": customerName,
    "payment_gateway": paymentGateway,
  };
}

class UserSettings {
  final int? settingsId;
  final int? uId;
  final int? rId;
  final String? address;
  final dynamic notifyMeChannel;
  final int? notifyMe;
  final int? sendReports;
  final dynamic signature;
  final dynamic specialCost;
  final String? specialPrice;
  final String? voiceSpecialPrice;
  final dynamic commissions;
  final String? commissionsNew;
  final int? previousPlanId;
  final dynamic dataShare;
  final String? countryCode;
  final dynamic deliveryUrl;
  final int? sendDelivery;
  final DateTime? dateEdited;
  final String? commRegime;
  final String? lowBalanceTrigger;
  final int? lowBalanceSmsCounter;
  final String? kycDone;
  final String? userConfig;
  final String? pushNotification;
  final int? airtimeLimit;
  final String? serviceRouting;
  final dynamic websiteHostingExpirationDate;
  final int? userid;
  final String? userCode;
  final String? username;
  final String? email;
  final dynamic sex;
  final String? phone;
  final String? street;
  final int? city;
  final int? state;
  final int? country;
  final DateTime? dob;
  final String? userType;
  final int? emailConfirm;
  final int? phoneConfirm;
  final int? confirmed;
  final String? refId;
  final DateTime? lastvisitdate;
  final DateTime? whenjoined;
  final DateTime? whenedited;
  final String? firstname;
  final String? lastname;
  final String? secretQuestion1;
  final String? secretAnswer1;
  final String? secretQuestion2;
  final String? secretAnswer2;
  final dynamic deletedMeta;
  final int? hasSetUpTransactionPin;
  final dynamic roleId;
  final String? fullname;

  UserSettings({
    this.settingsId,
    this.uId,
    this.rId,
    this.address,
    this.notifyMeChannel,
    this.notifyMe,
    this.sendReports,
    this.signature,
    this.specialCost,
    this.specialPrice,
    this.voiceSpecialPrice,
    this.commissions,
    this.commissionsNew,
    this.previousPlanId,
    this.dataShare,
    this.countryCode,
    this.deliveryUrl,
    this.sendDelivery,
    this.dateEdited,
    this.commRegime,
    this.lowBalanceTrigger,
    this.lowBalanceSmsCounter,
    this.kycDone,
    this.userConfig,
    this.pushNotification,
    this.airtimeLimit,
    this.serviceRouting,
    this.websiteHostingExpirationDate,
    this.userid,
    this.userCode,
    this.username,
    this.email,
    this.sex,
    this.phone,
    this.street,
    this.city,
    this.state,
    this.country,
    this.dob,
    this.userType,
    this.emailConfirm,
    this.phoneConfirm,
    this.confirmed,
    this.refId,
    this.lastvisitdate,
    this.whenjoined,
    this.whenedited,
    this.firstname,
    this.lastname,
    this.secretQuestion1,
    this.secretAnswer1,
    this.secretQuestion2,
    this.secretAnswer2,
    this.deletedMeta,
    this.hasSetUpTransactionPin,
    this.roleId,
    this.fullname,
  });

  UserSettings copyWith({
    int? settingsId,
    int? uId,
    int? rId,
    String? address,
    dynamic notifyMeChannel,
    int? notifyMe,
    int? sendReports,
    dynamic signature,
    dynamic specialCost,
    String? specialPrice,
    String? voiceSpecialPrice,
    dynamic commissions,
    String? commissionsNew,
    int? previousPlanId,
    dynamic dataShare,
    String? countryCode,
    dynamic deliveryUrl,
    int? sendDelivery,
    DateTime? dateEdited,
    String? commRegime,
    String? lowBalanceTrigger,
    int? lowBalanceSmsCounter,
    String? kycDone,
    String? userConfig,
    String? pushNotification,
    int? airtimeLimit,
    String? serviceRouting,
    dynamic websiteHostingExpirationDate,
    int? userid,
    String? userCode,
    String? username,
    String? email,
    dynamic sex,
    String? phone,
    String? street,
    int? city,
    int? state,
    int? country,
    DateTime? dob,
    String? userType,
    int? emailConfirm,
    int? phoneConfirm,
    int? confirmed,
    String? refId,
    DateTime? lastvisitdate,
    DateTime? whenjoined,
    DateTime? whenedited,
    String? firstname,
    String? lastname,
    String? secretQuestion1,
    String? secretAnswer1,
    String? secretQuestion2,
    String? secretAnswer2,
    dynamic deletedMeta,
    int? hasSetUpTransactionPin,
    dynamic roleId,
    String? fullname,
  }) => UserSettings(
    settingsId: settingsId ?? this.settingsId,
    uId: uId ?? this.uId,
    rId: rId ?? this.rId,
    address: address ?? this.address,
    notifyMeChannel: notifyMeChannel ?? this.notifyMeChannel,
    notifyMe: notifyMe ?? this.notifyMe,
    sendReports: sendReports ?? this.sendReports,
    signature: signature ?? this.signature,
    specialCost: specialCost ?? this.specialCost,
    specialPrice: specialPrice ?? this.specialPrice,
    voiceSpecialPrice: voiceSpecialPrice ?? this.voiceSpecialPrice,
    commissions: commissions ?? this.commissions,
    commissionsNew: commissionsNew ?? this.commissionsNew,
    previousPlanId: previousPlanId ?? this.previousPlanId,
    dataShare: dataShare ?? this.dataShare,
    countryCode: countryCode ?? this.countryCode,
    deliveryUrl: deliveryUrl ?? this.deliveryUrl,
    sendDelivery: sendDelivery ?? this.sendDelivery,
    dateEdited: dateEdited ?? this.dateEdited,
    commRegime: commRegime ?? this.commRegime,
    lowBalanceTrigger: lowBalanceTrigger ?? this.lowBalanceTrigger,
    lowBalanceSmsCounter: lowBalanceSmsCounter ?? this.lowBalanceSmsCounter,
    kycDone: kycDone ?? this.kycDone,
    userConfig: userConfig ?? this.userConfig,
    pushNotification: pushNotification ?? this.pushNotification,
    airtimeLimit: airtimeLimit ?? this.airtimeLimit,
    serviceRouting: serviceRouting ?? this.serviceRouting,
    websiteHostingExpirationDate:
        websiteHostingExpirationDate ?? this.websiteHostingExpirationDate,
    userid: userid ?? this.userid,
    userCode: userCode ?? this.userCode,
    username: username ?? this.username,
    email: email ?? this.email,
    sex: sex ?? this.sex,
    phone: phone ?? this.phone,
    street: street ?? this.street,
    city: city ?? this.city,
    state: state ?? this.state,
    country: country ?? this.country,
    dob: dob ?? this.dob,
    userType: userType ?? this.userType,
    emailConfirm: emailConfirm ?? this.emailConfirm,
    phoneConfirm: phoneConfirm ?? this.phoneConfirm,
    confirmed: confirmed ?? this.confirmed,
    refId: refId ?? this.refId,
    lastvisitdate: lastvisitdate ?? this.lastvisitdate,
    whenjoined: whenjoined ?? this.whenjoined,
    whenedited: whenedited ?? this.whenedited,
    firstname: firstname ?? this.firstname,
    lastname: lastname ?? this.lastname,
    secretQuestion1: secretQuestion1 ?? this.secretQuestion1,
    secretAnswer1: secretAnswer1 ?? this.secretAnswer1,
    secretQuestion2: secretQuestion2 ?? this.secretQuestion2,
    secretAnswer2: secretAnswer2 ?? this.secretAnswer2,
    deletedMeta: deletedMeta ?? this.deletedMeta,
    hasSetUpTransactionPin:
        hasSetUpTransactionPin ?? this.hasSetUpTransactionPin,
    roleId: roleId ?? this.roleId,
    fullname: fullname ?? this.fullname,
  );

  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
    settingsId: json["settings_id"] as int?,
    uId: json["u_id"] as int?,
    rId: json["r_id"] as int?,
    address: json["address"]?.toString(),
    notifyMeChannel: json["notifyMe_channel"],
    notifyMe: json["notifyMe"] as int?,
    sendReports: json["sendReports"] as int?,
    signature: json["signature"],
    specialCost: json["specialCost"],
    specialPrice: json["specialPrice"]?.toString(),
    voiceSpecialPrice: json["voice_specialPrice"]?.toString(),
    commissions: json["commissions"],
    commissionsNew: json["commissions_new"]?.toString(),
    previousPlanId: json["previous_plan_id"] as int?,
    dataShare: json["data_share"],
    countryCode: json["country_code"]?.toString(),
    deliveryUrl: json["DeliveryURL"],
    sendDelivery: json["sendDelivery"] as int?,
    dateEdited: json["date_edited"] == null || json["date_edited"] == ""
        ? null
        : DateTime.tryParse(json["date_edited"].toString()),
    commRegime: json["comm_regime"]?.toString(),
    lowBalanceTrigger: json["low_balance_trigger"]?.toString(),
    lowBalanceSmsCounter: json["low_balance_sms_counter"] as int?,
    kycDone: json["kyc_done"]?.toString(),
    userConfig: json["user_config"]?.toString(),
    pushNotification: json["push_notification"]?.toString(),
    airtimeLimit: json["airtime_limit"] as int?,
    serviceRouting: json["service_routing"]?.toString(),
    websiteHostingExpirationDate: json["website_hosting_expiration_date"],
    userid: json["userid"] as int?,
    userCode: json["user_code"]?.toString(),
    username: json["username"]?.toString(),
    email: json["email"]?.toString(),
    sex: json["sex"],
    phone: json["phone"]?.toString(),
    street: json["street"]?.toString(),
    city: json["city"] as int?,
    state: json["state"] as int?,
    country: json["country"] as int?,
    dob: _parseDob(json["dob"]),
    userType: json["user_type"]?.toString(),
    emailConfirm: json["email_confirm"] as int?,
    phoneConfirm: json["phone_confirm"] as int?,
    confirmed: json["confirmed"] as int?,
    refId: json["ref_id"]?.toString(),
    lastvisitdate: json["lastvisitdate"] == null || json["lastvisitdate"] == ""
        ? null
        : DateTime.tryParse(json["lastvisitdate"].toString()),
    whenjoined: json["whenjoined"] == null || json["whenjoined"] == ""
        ? null
        : DateTime.tryParse(json["whenjoined"].toString()),
    whenedited: json["whenedited"] == null || json["whenedited"] == ""
        ? null
        : DateTime.tryParse(json["whenedited"].toString()),
    firstname: json["firstname"]?.toString(),
    lastname: json["lastname"]?.toString(),
    secretQuestion1: json["secret_question1"]?.toString(),
    secretAnswer1: json["secret_answer1"]?.toString(),
    secretQuestion2: json["secret_question2"]?.toString(),
    secretAnswer2: json["secret_answer2"]?.toString(),
    deletedMeta: json["deleted_meta"],
    hasSetUpTransactionPin: json["has_set_up_transaction_pin"] as int?,
    roleId: json["role_id"],
    fullname: json["fullname"]?.toString(),
  );

  // Helper method to parse problematic date formats
  static DateTime? _parseDob(dynamic dobValue) {
    if (dobValue == null) return null;

    String dobString = dobValue.toString();

    // Handle the "0000-00-00" case
    if (dobString == "0000-00-00" || dobString.isEmpty) {
      return null;
    }

    return DateTime.tryParse(dobString);
  }

  Map<String, dynamic> toJson() => {
    "settings_id": settingsId,
    "u_id": uId,
    "r_id": rId,
    "address": address,
    "notifyMe_channel": notifyMeChannel,
    "notifyMe": notifyMe,
    "sendReports": sendReports,
    "signature": signature,
    "specialCost": specialCost,
    "specialPrice": specialPrice,
    "voice_specialPrice": voiceSpecialPrice,
    "commissions": commissions,
    "commissions_new": commissionsNew,
    "previous_plan_id": previousPlanId,
    "data_share": dataShare,
    "country_code": countryCode,
    "DeliveryURL": deliveryUrl,
    "sendDelivery": sendDelivery,
    "date_edited": dateEdited?.toIso8601String(),
    "comm_regime": commRegime,
    "low_balance_trigger": lowBalanceTrigger,
    "low_balance_sms_counter": lowBalanceSmsCounter,
    "kyc_done": kycDone,
    "user_config": userConfig,
    "push_notification": pushNotification,
    "airtime_limit": airtimeLimit,
    "service_routing": serviceRouting,
    "website_hosting_expiration_date": websiteHostingExpirationDate,
    "userid": userid,
    "user_code": userCode,
    "username": username,
    "email": email,
    "sex": sex,
    "phone": phone,
    "street": street,
    "city": city,
    "state": state,
    "country": country,
    "dob": dob?.toIso8601String(),
    "user_type": userType,
    "email_confirm": emailConfirm,
    "phone_confirm": phoneConfirm,
    "confirmed": confirmed,
    "ref_id": refId,
    "lastvisitdate": lastvisitdate?.toIso8601String(),
    "whenjoined": whenjoined?.toIso8601String(),
    "whenedited": whenedited?.toIso8601String(),
    "firstname": firstname,
    "lastname": lastname,
    "secret_question1": secretQuestion1,
    "secret_answer1": secretAnswer1,
    "secret_question2": secretQuestion2,
    "secret_answer2": secretAnswer2,
    "deleted_meta": deletedMeta,
    "has_set_up_transaction_pin": hasSetUpTransactionPin,
    "role_id": roleId,
    "fullname": fullname,
  };
}

class WebsiteData {
  final String? siteTitle;
  final String? theme;
  final String? address;
  final String? websiteUrl;
  final String? websiteEmail;
  final String? phone;
  final String? whatsappLink;
  final String? whatsappLinkGroup;
  final String? websiteWhatsappPhone;
  final String? whatsappPhone;
  final dynamic atmProviders;
  final FilterParameter? filterParameter;
  final List<FilterSearch>? filterSearch;

  WebsiteData({
    this.siteTitle,
    this.theme,
    this.address,
    this.websiteUrl,
    this.websiteEmail,
    this.phone,
    this.whatsappLink,
    this.whatsappLinkGroup,
    this.websiteWhatsappPhone,
    this.whatsappPhone,
    this.atmProviders,
    this.filterParameter,
    this.filterSearch,
  });

  WebsiteData copyWith({
    String? siteTitle,
    String? theme,
    String? address,
    String? websiteUrl,
    String? websiteEmail,
    String? phone,
    String? whatsappLink,
    String? whatsappLinkGroup,
    String? websiteWhatsappPhone,
    String? whatsappPhone,
    dynamic atmProviders,
    FilterParameter? filterParameter,
    List<FilterSearch>? filterSearch,
  }) => WebsiteData(
    siteTitle: siteTitle ?? this.siteTitle,
    theme: theme ?? this.theme,
    address: address ?? this.address,
    websiteUrl: websiteUrl ?? this.websiteUrl,
    websiteEmail: websiteEmail ?? this.websiteEmail,
    phone: phone ?? this.phone,
    whatsappLink: whatsappLink ?? this.whatsappLink,
    whatsappLinkGroup: whatsappLinkGroup ?? this.whatsappLinkGroup,
    websiteWhatsappPhone: websiteWhatsappPhone ?? this.websiteWhatsappPhone,
    whatsappPhone: whatsappPhone ?? this.whatsappPhone,
    atmProviders: atmProviders ?? this.atmProviders,
    filterParameter: filterParameter ?? this.filterParameter,
    filterSearch: filterSearch ?? this.filterSearch,
  );

  factory WebsiteData.fromJson(Map<String, dynamic> json) => WebsiteData(
    siteTitle: json["site_title"]?.toString(),
    theme: json["theme"]?.toString(),
    address: json["address"]?.toString(),
    websiteUrl: json["website_url"]?.toString(),
    websiteEmail: json["website_email"]?.toString(),
    phone: json["phone"]?.toString(),
    whatsappLink: json["whatsapp_link"]?.toString(),
    whatsappLinkGroup: json["whatsapp_link_group"]?.toString(),
    websiteWhatsappPhone: json["website_whatsapp_phone"]?.toString(),
    whatsappPhone: json["whatsapp_phone"]?.toString(),
    atmProviders: json["atm_providers"],
    filterParameter: json["filter_parameter"] == null
        ? null
        : FilterParameter.fromJson(json["filter_parameter"]),
    filterSearch: json["filter_search"] == null
        ? []
        : List<FilterSearch>.from(
            json["filter_search"]!.map((x) => FilterSearch.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "site_title": siteTitle,
    "theme": theme,
    "address": address,
    "website_url": websiteUrl,
    "website_email": websiteEmail,
    "phone": phone,
    "whatsapp_link": whatsappLink,
    "whatsapp_link_group": whatsappLinkGroup,
    "website_whatsapp_phone": websiteWhatsappPhone,
    "whatsapp_phone": whatsappPhone,
    "atm_providers": atmProviders,
    "filter_parameter": filterParameter?.toJson(),
    "filter_search": filterSearch == null
        ? []
        : List<dynamic>.from(filterSearch!.map((x) => x.toJson())),
  };
}

class FilterParameter {
  final WalletTxn? walletTxn;
  final RechargeTxn? rechargeTxn;

  FilterParameter({this.walletTxn, this.rechargeTxn});

  FilterParameter copyWith({WalletTxn? walletTxn, RechargeTxn? rechargeTxn}) =>
      FilterParameter(
        walletTxn: walletTxn ?? this.walletTxn,
        rechargeTxn: rechargeTxn ?? this.rechargeTxn,
      );

  factory FilterParameter.fromJson(Map<String, dynamic> json) =>
      FilterParameter(
        walletTxn: json["wallet_txn"] == null
            ? null
            : WalletTxn.fromJson(json["wallet_txn"]),
        rechargeTxn: json["recharge_txn"] == null
            ? null
            : RechargeTxn.fromJson(json["recharge_txn"]),
      );

  Map<String, dynamic> toJson() => {
    "wallet_txn": walletTxn?.toJson(),
    "recharge_txn": rechargeTxn?.toJson(),
  };
}

class RechargeTxn {
  final List<Category>? category;

  RechargeTxn({this.category});

  RechargeTxn copyWith({List<Category>? category}) =>
      RechargeTxn(category: category ?? this.category);

  factory RechargeTxn.fromJson(Map<String, dynamic> json) => RechargeTxn(
    category: json["category"] == null
        ? []
        : List<Category>.from(
            json["category"]!.map((x) => Category.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "category": category == null
        ? []
        : List<dynamic>.from(category!.map((x) => x.toJson())),
  };
}

class Category {
  final String? name;
  final String? slug;

  Category({this.name, this.slug});

  Category copyWith({String? name, String? slug}) =>
      Category(name: name ?? this.name, slug: slug ?? this.slug);

  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(name: json["name"]?.toString(), slug: json["slug"]?.toString());

  Map<String, dynamic> toJson() => {"name": name, "slug": slug};
}

class WalletTxn {
  final List<Category>? flow;
  final List<Category>? category;

  WalletTxn({this.flow, this.category});

  WalletTxn copyWith({List<Category>? flow, List<Category>? category}) =>
      WalletTxn(flow: flow ?? this.flow, category: category ?? this.category);

  factory WalletTxn.fromJson(Map<String, dynamic> json) => WalletTxn(
    flow: json["flow"] == null
        ? []
        : List<Category>.from(json["flow"]!.map((x) => Category.fromJson(x))),
    category: json["category"] == null
        ? []
        : List<Category>.from(
            json["category"]!.map((x) => Category.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "flow": flow == null
        ? []
        : List<dynamic>.from(flow!.map((x) => x.toJson())),
    "category": category == null
        ? []
        : List<dynamic>.from(category!.map((x) => x.toJson())),
  };
}

class FilterSearch {
  final String? label;
  final String? type;
  final String? name;
  final String? placeholder;
  final List<Option>? options;

  FilterSearch({
    this.label,
    this.type,
    this.name,
    this.placeholder,
    this.options,
  });

  FilterSearch copyWith({
    String? label,
    String? type,
    String? name,
    String? placeholder,
    List<Option>? options,
  }) => FilterSearch(
    label: label ?? this.label,
    type: type ?? this.type,
    name: name ?? this.name,
    placeholder: placeholder ?? this.placeholder,
    options: options ?? this.options,
  );

  factory FilterSearch.fromJson(Map<String, dynamic> json) => FilterSearch(
    label: json["label"]?.toString(),
    type: json["type"]?.toString(),
    name: json["name"]?.toString(),
    placeholder: json["placeholder"]?.toString(),
    options: json["options"] == null
        ? []
        : List<Option>.from(json["options"]!.map((x) => Option.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "label": label,
    "type": type,
    "name": name,
    "placeholder": placeholder,
    "options": options == null
        ? []
        : List<dynamic>.from(options!.map((x) => x.toJson())),
  };
}

class Option {
  final String? name;
  final String? value;

  Option({this.name, this.value});

  Option copyWith({String? name, String? value}) =>
      Option(name: name ?? this.name, value: value ?? this.value);

  factory Option.fromJson(Map<String, dynamic> json) =>
      Option(name: json["name"]?.toString(), value: json["value"]?.toString());

  Map<String, dynamic> toJson() => {"name": name, "value": value};
}
