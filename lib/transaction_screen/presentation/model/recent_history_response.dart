class RecentHistoryResponse {
  final String? serverMessage;
  final bool? status;
  final List<dynamic>? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final dynamic error;

  RecentHistoryResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.error,
  });

  RecentHistoryResponse copyWith({
    String? serverMessage,
    bool? status,
    List<dynamic>? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    dynamic error,
  }) => RecentHistoryResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    error: error ?? this.error,
  );

  factory RecentHistoryResponse.fromJson(Map<String, dynamic> json) =>
      RecentHistoryResponse(
        serverMessage: json["server_message"],
        status: json["status"],
        data: json["data"] == null
            ? []
            : List<dynamic>.from(json["data"]!.map((x) => x)),
        dataResult: json["data_result"] == null
            ? []
            : List<dynamic>.from(json["data_result"]!.map((x) => x)),
        errorData: json["error_data"] == null
            ? []
            : List<dynamic>.from(json["error_data"]!.map((x) => x)),
        error: json["error"],
      );

  Map<String, dynamic> toJson() => {
    "server_message": serverMessage,
    "status": status,
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x)),
    "data_result": dataResult == null
        ? []
        : List<dynamic>.from(dataResult!.map((x) => x)),
    "error_data": errorData == null
        ? []
        : List<dynamic>.from(errorData!.map((x) => x)),
    "error": error,
  };
}
