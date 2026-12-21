class GetCurrentUnitResponse {
  final String? serverMessage;
  final bool? status;
  final GetCurrentData? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  GetCurrentUnitResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  GetCurrentUnitResponse copyWith({
    String? serverMessage,
    bool? status,
    GetCurrentData? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => GetCurrentUnitResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory GetCurrentUnitResponse.fromJson(Map<String, dynamic> json) =>
      GetCurrentUnitResponse(
        serverMessage: json["server_message"],
        status: json["status"],
        data: switch (json["data"]) {
          final Map<String, dynamic> data => GetCurrentData.fromJson(data),
          _ => null,
        },
        dataResult: json["data_result"] == null
            ? []
            : List<dynamic>.from(json["data_result"].map((x) => x)),
        errorData: json["error_data"] == null
            ? []
            : List<dynamic>.from(json["error_data"].map((x) => x)),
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

class GetCurrentData {
  final double? currentUnit;
  final double? shareCountRate;
  final String? trueResponse;

  GetCurrentData({this.currentUnit, this.shareCountRate, this.trueResponse});

  GetCurrentData copyWith({
    double? currentUnit,
    double? shareCountRate,
    String? trueResponse,
  }) => GetCurrentData(
    currentUnit: currentUnit ?? this.currentUnit,
    shareCountRate: shareCountRate ?? this.shareCountRate,
    trueResponse: trueResponse ?? this.trueResponse,
  );

  factory GetCurrentData.fromJson(Map<String, dynamic> json) => GetCurrentData(
    currentUnit: _readNumber(json["current_unit"]),
    shareCountRate: _readNumber(json["share_count_rate"]),
    trueResponse: json["true_response"],
  );

  static double? _readNumber(Object? value) {
    final number = double.tryParse(value?.toString() ?? '');
    return number?.isFinite == true ? number : null;
  }

  Map<String, dynamic> toJson() => {
    "current_unit": currentUnit,
    "share_count_rate": shareCountRate,
    "true_response": trueResponse,
  };
}
