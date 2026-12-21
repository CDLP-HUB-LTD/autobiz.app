class DeployBackendResponse {
  final String? serverMessage;
  final bool? status;
  final DeployData? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  DeployBackendResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  DeployBackendResponse copyWith({
    String? serverMessage,
    bool? status,
    DeployData? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => DeployBackendResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory DeployBackendResponse.fromJson(Map<String, dynamic> json) =>
      DeployBackendResponse(
        serverMessage: json["server_message"],
        status: json["status"],
        data: json["data"] is Map<String, dynamic>
            ? DeployData.fromJson(json["data"])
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

class DeployData {
  final String? trueResponse;

  DeployData({this.trueResponse});

  DeployData copyWith({String? trueResponse}) =>
      DeployData(trueResponse: trueResponse ?? this.trueResponse);

  factory DeployData.fromJson(Map<String, dynamic> json) =>
      DeployData(trueResponse: json["true_response"]);

  Map<String, dynamic> toJson() => {"true_response": trueResponse};
}
