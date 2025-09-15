class RegistrationScreenResponse {
  final String? serverMessage;
  final bool? status;
  final Data? data;
  final List<dynamic>? dataResult;
  final dynamic errorData; // can be Map, List, or null
  final String? textStatus;
  final dynamic error;

  RegistrationScreenResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  RegistrationScreenResponse copyWith({
    String? serverMessage,
    bool? status,
    Data? data,
    List<dynamic>? dataResult,
    dynamic errorData,
    String? textStatus,
    dynamic error,
  }) => RegistrationScreenResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory RegistrationScreenResponse.fromJson(Map<String, dynamic> json) {
    return RegistrationScreenResponse(
      serverMessage: json["server_message"],
      status: json["status"],
      data: (json["data"] != null && json["data"] is Map<String, dynamic>)
          ? Data.fromJson(json["data"] as Map<String, dynamic>)
          : null,
      dataResult: (json["data_result"] != null && json["data_result"] is List)
          ? List<dynamic>.from(json["data_result"])
          : [],
      errorData: json["error_data"], // dynamic (map, list, or string)
      textStatus: json["text_status"],
      error: json["error"],
    );
  }

  Map<String, dynamic> toJson() => {
    "server_message": serverMessage,
    "status": status,
    "data": data?.toJson(),
    "data_result": dataResult ?? [],
    "error_data": errorData,
    "text_status": textStatus,
    "error": error,
  };

  // Helper to get errorData as Map
  Map<String, dynamic>? get errorDataAsMap {
    if (errorData is Map<String, dynamic>) {
      return errorData as Map<String, dynamic>;
    }
    return null;
  }

  // Helper to get errorData as List
  List<dynamic>? get errorDataAsList {
    if (errorData is List<dynamic>) {
      return errorData as List<dynamic>;
    }
    return null;
  }

  // Helper to extract formatted error messages
  List<String> get formattedErrorMessages {
    List<String> errors = [];

    if (errorData != null) {
      if (errorData is Map<String, dynamic>) {
        (errorData as Map<String, dynamic>).forEach((field, error) {
          if (error is String) {
            errors.add(error);
          } else if (error is List && error.isNotEmpty) {
            errors.add(error.first.toString());
          }
        });
      } else if (errorData is List && (errorData as List).isNotEmpty) {
        List errorList = errorData as List;
        for (var error in errorList) {
          if (error is String) {
            errors.add(error);
          } else if (error is Map<String, dynamic>) {
            error.forEach((field, message) {
              if (message is String) {
                errors.add(message);
              }
            });
          }
        }
      }
    }

    return errors;
  }
}

class Data {
  final String? trueResponse;

  Data({this.trueResponse});

  Data copyWith({String? trueResponse}) =>
      Data(trueResponse: trueResponse ?? this.trueResponse);

  factory Data.fromJson(Map<String, dynamic> json) =>
      Data(trueResponse: json["true_response"]?.toString());

  Map<String, dynamic> toJson() => {"true_response": trueResponse};
}
