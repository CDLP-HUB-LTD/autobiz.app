class ListTicketsResponse {
  final String? serverMessage;
  final bool? status;
  final TicketsData? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  ListTicketsResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  factory ListTicketsResponse.fromJson(Map<String, dynamic> json) {
    return ListTicketsResponse(
      serverMessage: json['server_message'],
      status: json['status'],
      data: json['data'] != null ? TicketsData.fromJson(json['data']) : null,
      dataResult: json['data_result'] ?? [],
      errorData: json['error_data'] ?? [],
      textStatus: json['text_status'],
      error: json['error'],
    );
  }
}

class TicketsData {
  final List<Ticket>? tickets;
  final Pagination? pagination;
  final String? trueResponse;

  TicketsData({this.tickets, this.pagination, this.trueResponse});

  factory TicketsData.fromJson(Map<String, dynamic> json) {
    return TicketsData(
      tickets: (json['tickets'] as List<dynamic>?)
          ?.map((e) => Ticket.fromJson(e))
          .toList(),
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : null,
      trueResponse: json['true_response'],
    );
  }
}

class Ticket {
  final int? id;
  final String? ticketNumber;
  final String? title;
  final String? status;
  final String? priority;
  final String? createdAt;

  Ticket({
    this.id,
    this.ticketNumber,
    this.title,
    this.status,
    this.priority,
    this.createdAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      ticketNumber: json['ticket_number'],
      title: json['title'],
      status: json['status'],
      priority: json['priority'],
      createdAt: json['created_at'],
    );
  }
}

class Pagination {
  final int? page;
  final int? perPage;
  final int? total;
  final int? totalPages;

  Pagination({this.page, this.perPage, this.total, this.totalPages});

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'],
      perPage: json['per_page'],
      total: json['total'],
      totalPages: json['total_pages'],
    );
  }
}
