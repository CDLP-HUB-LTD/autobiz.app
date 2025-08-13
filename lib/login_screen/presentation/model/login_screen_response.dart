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
        serverMessage: json["server_message"],
        status: json["status"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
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
  final List<dynamic>? userAutoWalletAccount;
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
    List<dynamic>? userAutoWalletAccount,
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
    status: json["status"],
    timeTag: json["time_tag"] == null ? null : DateTime.parse(json["time_tag"]),
    userType: json["user_type"],
    apiKey: json["api_key"],
    displayManualBank: json["display_manual_bank"],
    checkPhoneActivation: json["check_phone_activation"],
    confirmPhoneNumber: json["confirm_phone_number"],
    hasAtmGateway: json["has_atm_gateway"],
    supportPhoneNumber: json["support_phone_number"],
    whatsappPhoneNumber: json["whatsapp_phone_number"],
    confirmUserId: json["confirm_user_id"],
    missingAutoWallet: json["missing_auto_wallet"],
    userAutoWalletAccount: json["user_auto_wallet_account"] == null
        ? []
        : List<dynamic>.from(json["user_auto_wallet_account"]!.map((x) => x)),
    username: json["username"],
    email: json["email"],
    fullname: json["fullname"],
    referralCode: json["referral_code"],
    totalReferral: json["total_referral"],
    userSettings: json["user_settings"] == null
        ? null
        : UserSettings.fromJson(json["user_settings"]),
    loginNotification: json["login_notification"],
    faq: json["faq"] == null
        ? []
        : List<dynamic>.from(json["faq"]!.map((x) => x)),
    termsCondition: json["terms_condition"],
    privacy: json["privacy"],
    kyc: json["kyc"] == null ? null : Kyc.fromJson(json["kyc"]),
    prices: json["prices"] == null ? null : Prices.fromJson(json["prices"]),
    websiteData: json["website_data"] == null
        ? null
        : WebsiteData.fromJson(json["website_data"]),
    connectedWebsites: json["connected_websites"],
    totalAmountSpentThisMonth: json["total_amount_spent_this_month"],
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
        : List<dynamic>.from(userAutoWalletAccount!.map((x) => x)),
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
    availability: json["availability"],
    verifier: json["verifier"],
    isNinVerified: json["is_nin_verified"],
    isBvnVerified: json["is_bvn_verified"],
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

class UserSettings {
  final int? settingsId;
  final int? uId;
  final int? rId;
  final dynamic address;
  final dynamic notifyMeChannel;
  final int? notifyMe;
  final int? sendReports;
  final dynamic signature;
  final dynamic specialCost;
  final String? specialPrice;
  final String? voiceSpecialPrice;
  final dynamic commissions;
  final String? commissionsNew;
  final dynamic previousPlanId;
  final dynamic dataShare;
  final String? countryCode;
  final dynamic deliveryUrl;
  final int? sendDelivery;
  final DateTime? dateEdited;
  final String? commRegime;
  final String? lowBalanceTrigger;
  final int? lowBalanceSmsCounter;
  final String? kycDone;
  final dynamic userConfig;
  final dynamic pushNotification;
  final int? airtimeLimit;
  final dynamic serviceRouting;
  final dynamic websiteHostingExpirationDate;
  final int? userid;
  final String? userCode;
  final String? username;
  final String? email;
  final dynamic sex;
  final String? phone;
  final dynamic street;
  final int? city;
  final int? state;
  final int? country;
  final String? dob;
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
  final dynamic secretQuestion1;
  final dynamic secretAnswer1;
  final dynamic secretQuestion2;
  final dynamic secretAnswer2;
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
    dynamic address,
    dynamic notifyMeChannel,
    int? notifyMe,
    int? sendReports,
    dynamic signature,
    dynamic specialCost,
    String? specialPrice,
    String? voiceSpecialPrice,
    dynamic commissions,
    String? commissionsNew,
    dynamic previousPlanId,
    dynamic dataShare,
    String? countryCode,
    dynamic deliveryUrl,
    int? sendDelivery,
    DateTime? dateEdited,
    String? commRegime,
    String? lowBalanceTrigger,
    int? lowBalanceSmsCounter,
    String? kycDone,
    dynamic userConfig,
    dynamic pushNotification,
    int? airtimeLimit,
    dynamic serviceRouting,
    dynamic websiteHostingExpirationDate,
    int? userid,
    String? userCode,
    String? username,
    String? email,
    dynamic sex,
    String? phone,
    dynamic street,
    int? city,
    int? state,
    int? country,
    String? dob,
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
    dynamic secretQuestion1,
    dynamic secretAnswer1,
    dynamic secretQuestion2,
    dynamic secretAnswer2,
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
    settingsId: json["settings_id"],
    uId: json["u_id"],
    rId: json["r_id"],
    address: json["address"],
    notifyMeChannel: json["notifyMe_channel"],
    notifyMe: json["notifyMe"],
    sendReports: json["sendReports"],
    signature: json["signature"],
    specialCost: json["specialCost"],
    specialPrice: json["specialPrice"],
    voiceSpecialPrice: json["voice_specialPrice"],
    commissions: json["commissions"],
    commissionsNew: json["commissions_new"],
    previousPlanId: json["previous_plan_id"],
    dataShare: json["data_share"],
    countryCode: json["country_code"],
    deliveryUrl: json["DeliveryURL"],
    sendDelivery: json["sendDelivery"],
    dateEdited: json["date_edited"] == null
        ? null
        : DateTime.parse(json["date_edited"]),
    commRegime: json["comm_regime"],
    lowBalanceTrigger: json["low_balance_trigger"],
    lowBalanceSmsCounter: json["low_balance_sms_counter"],
    kycDone: json["kyc_done"],
    userConfig: json["user_config"],
    pushNotification: json["push_notification"],
    airtimeLimit: json["airtime_limit"],
    serviceRouting: json["service_routing"],
    websiteHostingExpirationDate: json["website_hosting_expiration_date"],
    userid: json["userid"],
    userCode: json["user_code"],
    username: json["username"],
    email: json["email"],
    sex: json["sex"],
    phone: json["phone"],
    street: json["street"],
    city: json["city"],
    state: json["state"],
    country: json["country"],
    dob: json["dob"],
    userType: json["user_type"],
    emailConfirm: json["email_confirm"],
    phoneConfirm: json["phone_confirm"],
    confirmed: json["confirmed"],
    refId: json["ref_id"],
    lastvisitdate: json["lastvisitdate"] == null
        ? null
        : DateTime.parse(json["lastvisitdate"]),
    whenjoined: json["whenjoined"] == null
        ? null
        : DateTime.parse(json["whenjoined"]),
    whenedited: json["whenedited"] == null
        ? null
        : DateTime.parse(json["whenedited"]),
    firstname: json["firstname"],
    lastname: json["lastname"],
    secretQuestion1: json["secret_question1"],
    secretAnswer1: json["secret_answer1"],
    secretQuestion2: json["secret_question2"],
    secretAnswer2: json["secret_answer2"],
    deletedMeta: json["deleted_meta"],
    hasSetUpTransactionPin: json["has_set_up_transaction_pin"],
    roleId: json["role_id"],
    fullname: json["fullname"],
  );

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
    "dob": dob,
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
  final dynamic siteTitle;
  final dynamic theme;
  final dynamic address;
  final dynamic websiteUrl;
  final String? websiteEmail;
  final String? phone;
  final String? whatsappLink;
  final String? whatsappLinkGroup;
  final dynamic websiteWhatsappPhone;
  final dynamic whatsappPhone;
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
    dynamic siteTitle,
    dynamic theme,
    dynamic address,
    dynamic websiteUrl,
    String? websiteEmail,
    String? phone,
    String? whatsappLink,
    String? whatsappLinkGroup,
    dynamic websiteWhatsappPhone,
    dynamic whatsappPhone,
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
    siteTitle: json["site_title"],
    theme: json["theme"],
    address: json["address"],
    websiteUrl: json["website_url"],
    websiteEmail: json["website_email"],
    phone: json["phone"],
    whatsappLink: json["whatsapp_link"],
    whatsappLinkGroup: json["whatsapp_link_group"],
    websiteWhatsappPhone: json["website_whatsapp_phone"],
    whatsappPhone: json["whatsapp_phone"],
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
      Category(name: json["name"], slug: json["slug"]);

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
    label: json["label"],
    type: json["type"],
    name: json["name"],
    placeholder: json["placeholder"],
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
      Option(name: json["name"], value: json["value"]);

  Map<String, dynamic> toJson() => {"name": name, "value": value};
}
