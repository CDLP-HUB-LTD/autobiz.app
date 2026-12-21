class ValidateTicketRequest {
  final String process;
  final String cmd;
  final int ticketId;
  final String validationStatus;
  final String validationNotes;

  ValidateTicketRequest({
    required this.process,
    required this.cmd,
    required this.ticketId,
    required this.validationStatus,
    required this.validationNotes,
  });

  factory ValidateTicketRequest.fromJson(Map<String, dynamic> json) =>
      ValidateTicketRequest(
        process: json["process"],
        cmd: json["cmd"],
        ticketId: json["ticket_id"],
        validationStatus: json["validation_status"],
        validationNotes: json["validation_notes"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "ticket_id": ticketId,
    "validation_status": validationStatus,
    "validation_notes": validationNotes,
  };
}
