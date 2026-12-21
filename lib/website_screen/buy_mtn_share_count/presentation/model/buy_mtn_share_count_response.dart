class BuyMtnShareCountResponse {
  final String? serverMessage;
  final bool? status;
  final MtnShareData? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  BuyMtnShareCountResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  BuyMtnShareCountResponse copyWith({
    String? serverMessage,
    bool? status,
    MtnShareData? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => BuyMtnShareCountResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );
  factory BuyMtnShareCountResponse.fromJson(Map<String, dynamic> json) =>
      BuyMtnShareCountResponse(
        serverMessage: json["server_message"],
        status: json["status"],
        data: (json["data"] is Map<String, dynamic>)
            ? MtnShareData.fromJson(json["data"])
            : null,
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

class MtnShareData {
  final String? trueResponse;

  MtnShareData({this.trueResponse});

  MtnShareData copyWith({String? trueResponse}) =>
      MtnShareData(trueResponse: trueResponse ?? this.trueResponse);

  factory MtnShareData.fromJson(Map<String, dynamic> json) =>
      MtnShareData(trueResponse: json["true_response"]);

  Map<String, dynamic> toJson() => {"true_response": trueResponse};
}
