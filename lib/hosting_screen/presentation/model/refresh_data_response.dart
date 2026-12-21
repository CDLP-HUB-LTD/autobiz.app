class RefreshDataResponse {
  final String? serverMessage;
  final bool? status;
  final RefreshData? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final dynamic error;

  RefreshDataResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.error,
  });

  RefreshDataResponse copyWith({
    String? serverMessage,
    bool? status,
    RefreshData? data,
    List<dynamic>? dataResult,
    List<dynamic>? errorData,
    dynamic error,
  }) => RefreshDataResponse(
    serverMessage: serverMessage ?? this.serverMessage,
    status: status ?? this.status,
    data: data ?? this.data,
    dataResult: dataResult ?? this.dataResult,
    errorData: errorData ?? this.errorData,
    error: error ?? this.error,
  );

  factory RefreshDataResponse.fromJson(Map<String, dynamic> json) =>
      RefreshDataResponse(
        serverMessage: json["server_message"],
        status: json["status"],
        data: json["data"] == null ? null : RefreshData.fromJson(json["data"]),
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

class RefreshData {
  final num? totalAmountSpentThisMonth;
  final List<RecentActivity>? recentActivities;
  final String? walletBalance;

  RefreshData({
    this.totalAmountSpentThisMonth,
    this.recentActivities,
    this.walletBalance,
  });

  RefreshData copyWith({
    num? totalAmountSpentThisMonth,
    List<RecentActivity>? recentActivities,
    String? walletBalance,
  }) => RefreshData(
    totalAmountSpentThisMonth:
        totalAmountSpentThisMonth ?? this.totalAmountSpentThisMonth,
    recentActivities: recentActivities ?? this.recentActivities,
    walletBalance: walletBalance ?? this.walletBalance,
  );

  factory RefreshData.fromJson(Map<String, dynamic> json) => RefreshData(
    totalAmountSpentThisMonth: num.tryParse(
      json["total_amount_spent_this_month"]?.toString() ?? "",
    ),
    recentActivities: json["recent_activities"] == null
        ? []
        : List<RecentActivity>.from(
            json["recent_activities"]!.map((x) => RecentActivity.fromJson(x)),
          ),
    walletBalance: json["wallet_balance"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "total_amount_spent_this_month": totalAmountSpentThisMonth,
    "recent_activities": recentActivities == null
        ? []
        : List<dynamic>.from(recentActivities!.map((x) => x.toJson())),
    "wallet_balance": walletBalance,
  };
}

class RecentActivity {
  final int? wtId;
  final int? walletId;
  final int? userid;
  final int? rId;
  final String? beneficiary;
  final String? amount;
  final String? afterBalance;
  final DateTime? date;
  final String? remarks;
  final String? tranType;
  final String? status;
  final String? process;
  final String? txGateway;
  final dynamic txGatewayResponse;
  final int? rechargeTransId;

  RecentActivity({
    this.wtId,
    this.walletId,
    this.userid,
    this.rId,
    this.beneficiary,
    this.amount,
    this.afterBalance,
    this.date,
    this.remarks,
    this.tranType,
    this.status,
    this.process,
    this.txGateway,
    this.txGatewayResponse,
    this.rechargeTransId,
  });

  RecentActivity copyWith({
    int? wtId,
    int? walletId,
    int? userid,
    int? rId,
    String? beneficiary,
    String? amount,
    String? afterBalance,
    DateTime? date,
    String? remarks,
    String? tranType,
    String? status,
    String? process,
    String? txGateway,
    dynamic txGatewayResponse,
    int? rechargeTransId,
  }) => RecentActivity(
    wtId: wtId ?? this.wtId,
    walletId: walletId ?? this.walletId,
    userid: userid ?? this.userid,
    rId: rId ?? this.rId,
    beneficiary: beneficiary ?? this.beneficiary,
    amount: amount ?? this.amount,
    afterBalance: afterBalance ?? this.afterBalance,
    date: date ?? this.date,
    remarks: remarks ?? this.remarks,
    tranType: tranType ?? this.tranType,
    status: status ?? this.status,
    process: process ?? this.process,
    txGateway: txGateway ?? this.txGateway,
    txGatewayResponse: txGatewayResponse ?? this.txGatewayResponse,
    rechargeTransId: rechargeTransId ?? this.rechargeTransId,
  );

  factory RecentActivity.fromJson(Map<String, dynamic> json) => RecentActivity(
    wtId: json["wt_id"],
    walletId: json["wallet_id"],
    userid: json["userid"],
    rId: json["r_id"],
    beneficiary: json["beneficiary"],
    amount: json["amount"],
    afterBalance: json["after_balance"],
    date: json["date"] == null ? null : DateTime.parse(json["date"]),
    remarks: json["remarks"],
    tranType: json["tran_type"],
    status: json["status"],
    process: json["process"],
    txGateway: json["txGateway"],
    txGatewayResponse: json["txGatewayResponse"],
    rechargeTransId: json["recharge_trans_id"],
  );

  Map<String, dynamic> toJson() => {
    "wt_id": wtId,
    "wallet_id": walletId,
    "userid": userid,
    "r_id": rId,
    "beneficiary": beneficiary,
    "amount": amount,
    "after_balance": afterBalance,
    "date": date?.toIso8601String(),
    "remarks": remarks,
    "tran_type": tranType,
    "status": status,
    "process": process,
    "txGateway": txGateway,
    "txGatewayResponse": txGatewayResponse,
    "recharge_trans_id": rechargeTransId,
  };
}
