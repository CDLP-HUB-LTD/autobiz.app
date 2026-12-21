class GetHostingResponse {
  final String? serverMessage;
  final HostingData? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final dynamic error;

  GetHostingResponse({
    this.serverMessage,
    this.data,
    this.dataResult,
    this.errorData,
    this.error,
  });

  GetHostingResponse copyWith({
    String? serverMessage,
    HostingData? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    dynamic error,
  }) => GetHostingResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    error: error ?? this.error,
  );

  factory GetHostingResponse.fromJson(Map<String, dynamic> json) =>
      GetHostingResponse(
        serverMessage: json["server_message"],
        data: json["data"] == null ? null : HostingData.fromJson(json["data"]),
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
    "data": data?.toJson(),
    "data_result": dataResult == null
        ? []
        : List<dynamic>.from(dataResult!.map((x) => x)),
    "error_data": errorData == null
        ? []
        : List<dynamic>.from(errorData!.map((x) => x)),
    "error": error,
  };
}

class HostingData {
  final List<HostingPlan>? hostingPlans;
  final DbSize? dbSize;
  final num? bandwidth; // Changed from double? to num?
  final String? hosting;
  final Stats? stats;

  HostingData({
    this.hostingPlans,
    this.dbSize,
    this.bandwidth,
    this.hosting,
    this.stats,
  });

  HostingData copyWith({
    List<HostingPlan>? hostingPlans,
    DbSize? dbSize,
    num? bandwidth, // Changed from int? to num?
    String? hosting,
    Stats? stats,
  }) => HostingData(
    hostingPlans: hostingPlans ?? this.hostingPlans,
    dbSize: dbSize ?? this.dbSize,
    bandwidth: bandwidth ?? this.bandwidth, // Fixed casting issue
    hosting: hosting ?? this.hosting,
    stats: stats ?? this.stats,
  );

  factory HostingData.fromJson(Map<String, dynamic> json) => HostingData(
    hostingPlans: json["hosting_plans"] == null
        ? []
        : List<HostingPlan>.from(
            json["hosting_plans"]!.map((x) => HostingPlan.fromJson(x)),
          ),
    dbSize: json["db_size"] == null ? null : DbSize.fromJson(json["db_size"]),
    bandwidth: num.tryParse(json["bandwidth"]?.toString() ?? ""),
    hosting: json["hosting"],
    stats: json["stats"] == null ? null : Stats.fromJson(json["stats"]),
  );

  Map<String, dynamic> toJson() => {
    "hosting_plans": hostingPlans == null
        ? []
        : List<dynamic>.from(hostingPlans!.map((x) => x.toJson())),
    "db_size": dbSize?.toJson(),
    "bandwidth": bandwidth,
    "hosting": hosting,
    "stats": stats?.toJson(),
  };
}

class DbSize {
  final String? database;
  final String? sizeMb;

  DbSize({this.database, this.sizeMb});

  DbSize copyWith({String? database, String? sizeMb}) => DbSize(
    database: database ?? this.database,
    sizeMb: sizeMb ?? this.sizeMb,
  );

  factory DbSize.fromJson(Map<String, dynamic> json) =>
      DbSize(database: json["Database"], sizeMb: json["Size_MB"]);

  Map<String, dynamic> toJson() => {"Database": database, "Size_MB": sizeMb};
}

class HostingPlan {
  final int? id;
  final String? name;
  final String? price;
  final int? transactionsPerMonth;
  final String? databaseSize;
  final String? isCurrentPlan;

  HostingPlan({
    this.id,
    this.name,
    this.price,
    this.transactionsPerMonth,
    this.databaseSize,
    this.isCurrentPlan,
  });

  HostingPlan copyWith({
    int? id,
    String? name,
    String? price,
    int? transactionsPerMonth,
    String? databaseSize,
    String? isCurrentPlan,
  }) => HostingPlan(
    id: id ?? this.id,
    name: name ?? this.name,
    price: price ?? this.price,
    transactionsPerMonth: transactionsPerMonth ?? this.transactionsPerMonth,
    databaseSize: databaseSize ?? this.databaseSize,
    isCurrentPlan: isCurrentPlan ?? this.isCurrentPlan,
  );

  factory HostingPlan.fromJson(Map<String, dynamic> json) => HostingPlan(
    id: int.tryParse(json["id"]?.toString() ?? ""),
    name: json["name"],
    price: json["price"]?.toString(),
    transactionsPerMonth: int.tryParse(
      json["transactions_per_month"]?.toString() ?? "",
    ),
    databaseSize: json["database_size"]?.toString(),
    isCurrentPlan: json["is_current_plan"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "price": price,
    "transactions_per_month": transactionsPerMonth,
    "database_size": databaseSize,
    "is_current_plan": isCurrentPlan,
  };
}

class Stats {
  final String? bandwidthUsage;
  final String? databaseUsage;

  Stats({this.bandwidthUsage, this.databaseUsage});

  Stats copyWith({String? bandwidthUsage, String? databaseUsage}) => Stats(
    bandwidthUsage: bandwidthUsage ?? this.bandwidthUsage,
    databaseUsage: databaseUsage ?? this.databaseUsage,
  );

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
    bandwidthUsage: json["bandwidth_usage"],
    databaseUsage: json["database_usage"],
  );

  Map<String, dynamic> toJson() => {
    "bandwidth_usage": bandwidthUsage,
    "database_usage": databaseUsage,
  };
}
