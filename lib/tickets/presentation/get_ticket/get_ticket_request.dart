class GetTicketDetailsRequest {
  final String process;
  final String cmd;
  final int ticketId;

  GetTicketDetailsRequest({
    required this.process,
    required this.cmd,
    required this.ticketId,
  });

  Map<String, dynamic> toJson() {
    return {"process": process, "cmd": cmd, "ticket_id": ticketId};
  }
}
