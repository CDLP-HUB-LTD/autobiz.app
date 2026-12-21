class AddTicketCommentRequest {
  final String process;
  final String cmd;
  final int ticketId;
  final String comment;
  final String images;

  AddTicketCommentRequest({
    required this.process,
    required this.cmd,
    required this.ticketId,
    required this.comment,
    required this.images,
  });

  factory AddTicketCommentRequest.fromJson(Map<String, dynamic> json) =>
      AddTicketCommentRequest(
        process: json["process"],
        cmd: json["cmd"],
        ticketId: json["ticket_id"],
        comment: json["comment"],
        images: json["images"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "ticket_id": ticketId,
    "comment": comment,
    "images": images,
  };
}
