// ignore_for_file: avoid_print

class VerifyEmailResponse {
  final String? serverMessage;
  final bool? status;
  final Data? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  VerifyEmailResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  VerifyEmailResponse copyWith({
    String? serverMessage,
    bool? status,
    Data? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => VerifyEmailResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory VerifyEmailResponse.fromJson(Map<String, dynamic> json) =>
      VerifyEmailResponse(
        serverMessage: json["server_message"],
        status: json["status"],
        // ✅ Fixed: Handle both empty array [] and object cases
        data: _parseData(json["data"]),
        dataResult: json["data_result"] == null
            ? []
            : List<dynamic>.from(json["data_result"]!.map((x) => x)),
        errorData: json["error_data"] == null
            ? []
            : List<dynamic>.from(json["error_data"]!.map((x) => x)),
        textStatus: json["text_status"],
        error: json["error"],
      );

  // ✅ Helper method to safely parse data field
  static Data? _parseData(dynamic dataJson) {
    if (dataJson == null) {
      return null;
    }

    // If it's a List (empty array []), return null
    if (dataJson is List) {
      return null;
    }

    // If it's a Map, try to parse as Data object
    if (dataJson is Map<String, dynamic>) {
      try {
        return Data.fromJson(dataJson);
      } catch (e) {
        print('Error parsing Data object: $e');
        return null;
      }
    }

    // For any other type, return null
    return null;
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
  final String? trueResponse;

  Data({this.trueResponse});

  Data copyWith({String? trueResponse}) =>
      Data(trueResponse: trueResponse ?? this.trueResponse);

  factory Data.fromJson(Map<String, dynamic> json) =>
      Data(trueResponse: json["true_response"]);

  Map<String, dynamic> toJson() => {"true_response": trueResponse};
}
