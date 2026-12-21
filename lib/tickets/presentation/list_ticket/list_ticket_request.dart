// list_ticket_request.dart

class ListTicketsRequest {
  final String process;
  final String cmd;
  final String? status; // Make this nullable/optional
  final int page;
  final int perPage;

  ListTicketsRequest({
    required this.process,
    required this.cmd,
    this.status, // Optional parameter - don't require it
    required this.page,
    required this.perPage,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'process': process,
      'cmd': cmd,
      'page': page,
      'per_page': perPage,
    };

    // Only include status in request if it's provided and not empty
    // This way when status is null, the API will return ALL tickets
    if (status != null && status!.isNotEmpty) {
      json['status'] = status;
    }

    print('[log] Request data: $json'); // Debug log

    return json;
  }

  factory ListTicketsRequest.fromJson(Map<String, dynamic> json) {
    return ListTicketsRequest(
      process: json['process'] as String,
      cmd: json['cmd'] as String,
      status: json['status'] as String?,
      page: json['page'] as int,
      perPage: json['per_page'] as int,
    );
  }
}
