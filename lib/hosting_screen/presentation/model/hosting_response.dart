// To parse this JSON data, do
//
//     final hostingResponse = hostingResponseFromJson(jsonString);

import 'dart:convert';

HostingResponse hostingResponseFromJson(String str) =>
    HostingResponse.fromJson(json.decode(str));

String hostingResponseToJson(HostingResponse data) =>
    json.encode(data.toJson());

class HostingResponse {
  final String? serverMessage;
  final Data? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final dynamic error;

  HostingResponse({
    this.serverMessage,
    this.data,
    this.dataResult,
    this.errorData,
    this.error,
  });

  HostingResponse copyWith({
    String? serverMessage,
    Data? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    dynamic error,
  }) => HostingResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    error: error ?? this.error,
  );

  factory HostingResponse.fromJson(Map<String, dynamic> json) =>
      HostingResponse(
        serverMessage: json["server_message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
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

class Data {
  final List<HostingPlan>? hostingPlans;
  final DbSize? dbSize;
  final int? bandwidth;
  final String? hosting;
  final Stats? stats;

  Data({
    this.hostingPlans,
    this.dbSize,
    this.bandwidth,
    this.hosting,
    this.stats,
  });

  Data copyWith({
    List<HostingPlan>? hostingPlans,
    DbSize? dbSize,
    int? bandwidth,
    String? hosting,
    Stats? stats,
  }) => Data(
    hostingPlans: hostingPlans ?? this.hostingPlans,
    dbSize: dbSize ?? this.dbSize,
    bandwidth: bandwidth ?? this.bandwidth,
    hosting: hosting ?? this.hosting,
    stats: stats ?? this.stats,
  );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    hostingPlans: json["hosting_plans"] == null
        ? []
        : List<HostingPlan>.from(
            json["hosting_plans"]!.map((x) => HostingPlan.fromJson(x)),
          ),
    dbSize: json["db_size"] == null ? null : DbSize.fromJson(json["db_size"]),
    bandwidth: json["bandwidth"],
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
    id: json["id"],
    name: json["name"],
    price: json["price"],
    transactionsPerMonth: json["transactions_per_month"],
    databaseSize: json["database_size"],
    isCurrentPlan: json["is_current_plan"],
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
