class GetConnectedWebsiteResponse {
  final String? serverMessage;
  final bool? status;
  final List<GetConnectedDatum>? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus; // Added missing field
  final dynamic error;

  GetConnectedWebsiteResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  GetConnectedWebsiteResponse copyWith({
    String? serverMessage,
    bool? status,
    List<GetConnectedDatum>? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    String? textStatus,
    dynamic error,
  }) => GetConnectedWebsiteResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    textStatus: textStatus ?? this.textStatus,
    error: error ?? this.error,
  );

  factory GetConnectedWebsiteResponse.fromJson(Map<String, dynamic> json) {
    // ✅ FIXED: Handle both scenarios - when data is List vs when data is Map
    List<GetConnectedDatum>? parsedData;

    if (json["data"] is List) {
      // Success case: data is a list of websites
      try {
        parsedData = List<GetConnectedDatum>.from(
          (json["data"] as List).map((x) => GetConnectedDatum.fromJson(x)),
        );
      } catch (e) {
        parsedData = [];
      }
    } else {
      // Error case: data is a map with message
      parsedData = [];
    }

    return GetConnectedWebsiteResponse(
      serverMessage: json["server_message"],
      status: json["status"],
      data: parsedData,
      dataResult: json["data_result"] == null
          ? []
          : List<dynamic>.from(json["data_result"]!.map((x) => x)),
      errorData: json["error_data"] == null
          ? []
          : List<dynamic>.from(json["error_data"]!.map((x) => x)),
      textStatus: json["text_status"], // Added missing field
      error: json["error"],
    );
  }

  Map<String, dynamic> toJson() => {
    "server_message": serverMessage,
    "status": status,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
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

class GetConnectedDatum {
  final int? id;
  final String? domainName;
  final String? ownerUsername;
  final String? domainUrl;
  final String? status;

  GetConnectedDatum({
    this.id,
    this.domainName,
    this.ownerUsername,
    this.domainUrl,
    this.status,
  });

  GetConnectedDatum copyWith({
    int? id,
    String? domainName,
    String? ownerUsername,
    String? domainUrl,
    String? status,
  }) => GetConnectedDatum(
    id: id ?? this.id,
    domainName: domainName ?? this.domainName,
    ownerUsername: ownerUsername ?? this.ownerUsername,
    domainUrl: domainUrl ?? this.domainUrl,
    status: status ?? this.status,
  );

  factory GetConnectedDatum.fromJson(Map<String, dynamic> json) =>
      GetConnectedDatum(
        id: json["id"],
        domainName: json["domain_name"],
        ownerUsername: json["owner_username"],
        domainUrl: json["domain_url"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "domain_name": domainName,
    "owner_username": ownerUsername,
    "domain_url": domainUrl,
    "status": status,
  };
}
