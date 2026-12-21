class CreateTicketResponse {
  final bool? status; // Changed from serverStatus
  final String? textStatus;
  final String? serverMessage;
  final Data? data;

  CreateTicketResponse({
    this.status,
    this.textStatus,
    this.serverMessage,
    this.data,
  });

  factory CreateTicketResponse.fromJson(Map<String, dynamic> json) =>
      CreateTicketResponse(
        status: json["status"], // Changed from "server_status"
        textStatus: json["text_status"],
        serverMessage: json["server_message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "status": status, // Changed from "server_status"
    "text_status": textStatus,
    "server_message": serverMessage,
    "data": data?.toJson(),
  };
}

class Data {
  final int? ticketId;
  final String? trueResponse; // Added this field from API response

  Data({this.ticketId, this.trueResponse});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    ticketId: json["ticket_id"],
    trueResponse: json["true_response"], // Added this
  );

  Map<String, dynamic> toJson() => {
    "ticket_id": ticketId,
    "true_response": trueResponse, // Added this
  };
}
