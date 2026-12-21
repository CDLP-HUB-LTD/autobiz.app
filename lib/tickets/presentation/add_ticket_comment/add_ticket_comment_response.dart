class AddTicketCommentResponse {
  final bool? status;
  final String? textStatus;
  final String? serverMessage;
  final Data? data;

  AddTicketCommentResponse({
    this.status,
    this.textStatus,
    this.serverMessage,
    this.data,
  });

  factory AddTicketCommentResponse.fromJson(Map<String, dynamic> json) =>
      AddTicketCommentResponse(
        status: json["status"],
        textStatus: json["text_status"],
        serverMessage: json["server_message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "text_status": textStatus,
    "server_message": serverMessage,
    "data": data?.toJson(),
  };
}

class Data {
  final int? commentId;
  final String? trueResponse; // Added this field from API response

  Data({this.commentId, this.trueResponse});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    commentId: json["comment_id"],
    trueResponse: json["true_response"], // Added this
  );

  Map<String, dynamic> toJson() => {
    "comment_id": commentId, "true_response": trueResponse, // Added this
  };
}
