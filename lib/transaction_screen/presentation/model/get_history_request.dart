class GetHistoryRequest {
  final String process;
  final String cmd;
  final int start;
  final int length;
  final FilterData filterData;

  GetHistoryRequest({
    required this.process,
    required this.cmd,
    required this.start,
    required this.length,
    required this.filterData,
  });

  GetHistoryRequest copyWith({
    String? process,
    String? cmd,
    int? start,
    int? length,
    FilterData? filterData,
  }) => GetHistoryRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    start: start ?? this.start,
    length: length ?? this.length,
    filterData: filterData ?? this.filterData,
  );

  factory GetHistoryRequest.fromJson(Map<String, dynamic> json) =>
      GetHistoryRequest(
        process: json["process"],
        cmd: json["cmd"],
        start: json["start"],
        length: json["length"],
        filterData: FilterData.fromJson({
          ...json["filterData"] as Map<String, dynamic>,
          "archive_month": json["archive_month"],
        }),
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "supports_pagination": 1,
    if (filterData.archiveMonth != null)
      "archive_month": filterData.archiveMonth,
    "start": start,
    "length": length,
    "filterData": filterData.toJson(),
  };
}

class FilterData {
  final String process;
  final String startDate;
  final String endDate;
  final String? archiveMonth;
  final num? amountMin;
  final num? amountMax;

  FilterData({
    required this.process,
    required this.startDate,
    required this.endDate,
    this.archiveMonth,
    required this.amountMin,
    required this.amountMax,
  });

  FilterData copyWith({
    String? process,
    String? startDate,
    String? endDate,
    num? amountMin,
    num? amountMax,
  }) => FilterData(
    process: process ?? this.process,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    archiveMonth: archiveMonth,
    amountMin: amountMin ?? this.amountMin,
    amountMax: amountMax ?? this.amountMax,
  );

  factory FilterData.fromJson(Map<String, dynamic> json) => FilterData(
    process: json["process"],
    startDate: json["start_date"],
    archiveMonth: json["archive_month"],
    endDate: json["end_date"],
    amountMin: json["amount_min"],
    amountMax: json["amount_max"],
  );

  Map<String, dynamic> toJson() => {
    "process": process,
    "start_date": startDate,
    "end_date": endDate,
    "amount_min": amountMin,
    "amount_max": amountMax,
  };
}
