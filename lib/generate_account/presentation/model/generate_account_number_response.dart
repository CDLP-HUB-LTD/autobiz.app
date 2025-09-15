class GenerateAccountNumberResponse {
  final String? serverMessage;
  final bool? status;
  final Data? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  GenerateAccountNumberResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  GenerateAccountNumberResponse copyWith({
    String? serverMessage,
    bool? status,
    Data? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => GenerateAccountNumberResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory GenerateAccountNumberResponse.fromJson(Map<String, dynamic> json) =>
      GenerateAccountNumberResponse(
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
  final String? trueResponse;
  final AccountInfo? account0;
  final AccountInfo? account1;

  Data({this.trueResponse, this.account0, this.account1});

  Data copyWith({
    String? trueResponse,
    AccountInfo? account0,
    AccountInfo? account1,
  }) => Data(
    trueResponse: trueResponse ?? this.trueResponse,
    account0: account0 ?? this.account0,
    account1: account1 ?? this.account1,
  );

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      trueResponse: json["true_response"],
      account0: json["0"] != null ? AccountInfo.fromJson(json["0"]) : null,
      account1: json["1"] != null ? AccountInfo.fromJson(json["1"]) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {"true_response": trueResponse};
    if (account0 != null) data["0"] = account0!.toJson();
    if (account1 != null) data["1"] = account1!.toJson();
    return data;
  }

  // Helper method to get the first available account
  AccountInfo? get firstAccount => account0 ?? account1;
}

class AccountInfo {
  final String? bankName;
  final String? accountNumber;
  final String? customerName;
  final String? paymentGateway;

  AccountInfo({
    this.bankName,
    this.accountNumber,
    this.customerName,
    this.paymentGateway,
  });

  AccountInfo copyWith({
    String? bankName,
    String? accountNumber,
    String? customerName,
    String? paymentGateway,
  }) => AccountInfo(
    bankName: bankName ?? this.bankName,
    accountNumber: accountNumber ?? this.accountNumber,
    customerName: customerName ?? this.customerName,
    paymentGateway: paymentGateway ?? this.paymentGateway,
  );

  factory AccountInfo.fromJson(Map<String, dynamic> json) => AccountInfo(
    bankName: json["bank_name"],
    accountNumber: json["account_number"]?.toString(), // Ensure it's a String
    customerName: json["customer_name"],
    paymentGateway: json["payment_gateway"],
  );

  Map<String, dynamic> toJson() => {
    "bank_name": bankName,
    "account_number": accountNumber,
    "customer_name": customerName,
    "payment_gateway": paymentGateway,
  };
}
