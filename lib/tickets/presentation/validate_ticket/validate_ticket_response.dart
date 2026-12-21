class ValidateTicketResponse {
  final bool? serverStatus;
  final String? textStatus;
  final String? serverMessage;
  final Data? data;

  ValidateTicketResponse({
    this.serverStatus,
    this.textStatus,
    this.serverMessage,
    this.data,
  });

  factory ValidateTicketResponse.fromJson(Map<String, dynamic> json) =>
      ValidateTicketResponse(
        serverStatus: switch (json["status"] ?? json["server_status"]) {
          true || 1 || "1" || "true" => true,
          false || 0 || "0" || "false" => false,
          _ => json["text_status"]?.toString().toLowerCase() == "success",
        },
        textStatus: json["text_status"],
        serverMessage: json["server_message"],
        data: json["data"] is Map<String, dynamic>
            ? Data.fromJson(json["data"])
            : null,
      );

  Map<String, dynamic> toJson() => {
    "server_status": serverStatus,
    "text_status": textStatus,
    "server_message": serverMessage,
    "data": data?.toJson(),
  };
}

class Data {
  final TicketInfo? ticket;

  Data({this.ticket});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    ticket: json["ticket"] is Map<String, dynamic>
        ? TicketInfo.fromJson(json["ticket"])
        : null,
  );

  Map<String, dynamic> toJson() => {"ticket": ticket?.toJson()};
}

class TicketInfo {
  final int? id;
  final String? status;
  final String? validationCompletedAt;
  final String? validationStatus;
  final String? validationNotes;

  TicketInfo({
    this.id,
    this.status,
    this.validationCompletedAt,
    this.validationStatus,
    this.validationNotes,
  });

  factory TicketInfo.fromJson(Map<String, dynamic> json) => TicketInfo(
    id: int.tryParse(json["id"]?.toString() ?? ""),
    status: json["status"],
    validationCompletedAt: json["validation_completed_at"],
    validationStatus: json["validation_status"],
    validationNotes: json["validation_notes"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "status": status,
    "validation_completed_at": validationCompletedAt,
    "validation_status": validationStatus,
    "validation_notes": validationNotes,
  };
}
