// GetTicketDetailsResponse
class GetTicketDetailsResponse {
  final String? serverMessage;
  final bool? status;
  final TicketDetailsData? data;
  final List<dynamic>? dataResult;
  final List<dynamic>? errorData;
  final String? textStatus;
  final dynamic error;

  GetTicketDetailsResponse({
    this.serverMessage,
    this.status,
    this.data,
    this.dataResult,
    this.errorData,
    this.textStatus,
    this.error,
  });

  factory GetTicketDetailsResponse.fromJson(Map<String, dynamic> json) {
    return GetTicketDetailsResponse(
      serverMessage: json['server_message'],
      status: json['status'],
      data: json['data'] != null
          ? TicketDetailsData.fromJson(json['data'])
          : null,
      dataResult: json['data_result'] ?? [],
      errorData: json['error_data'] ?? [],
      textStatus: json['text_status'],
      error: json['error'],
    );
  }
}

// TicketDetailsData - contains ticket, comments, subtasks
class TicketDetailsData {
  final TicketData? ticket;
  final List<TicketComment>? comments;
  final List<dynamic>? subtasks;
  final String? trueResponse;

  TicketDetailsData({
    this.ticket,
    this.comments,
    this.subtasks,
    this.trueResponse,
  });

  factory TicketDetailsData.fromJson(Map<String, dynamic> json) {
    return TicketDetailsData(
      ticket: json['ticket'] != null
          ? TicketData.fromJson(json['ticket'])
          : null,
      comments: json['comments'] != null
          ? (json['comments'] as List)
                .map((e) => TicketComment.fromJson(e))
                .toList()
          : [],
      subtasks: json['subtasks'] ?? [],
      trueResponse: json['true_response'],
    );
  }
}

// TicketData - the actual ticket details
class TicketData {
  final int? id;
  final String? title;
  final String? description;
  final String? status;
  final String? priority;
  final int? assigneeId;
  final String? assigneeName;
  final String? assigneeEmail;
  final int? validatorId;
  final String? validatorName;
  final String? validatorEmail;
  final String? requesterName;
  final String? requesterEmail;
  final String? createdAt;
  final String? updatedAt;
  final String? dueDate;
  final String? images;

  TicketData({
    this.id,
    this.title,
    this.description,
    this.status,
    this.priority,
    this.assigneeId,
    this.assigneeName,
    this.assigneeEmail,
    this.validatorId,
    this.validatorName,
    this.validatorEmail,
    this.requesterName,
    this.requesterEmail,
    this.createdAt,
    this.updatedAt,
    this.dueDate,
    this.images,
  });

  factory TicketData.fromJson(Map<String, dynamic> json) {
    return TicketData(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      priority: json['priority'],
      assigneeId: json['assignee_id'],
      assigneeName: json['assignee_name'],
      assigneeEmail: json['assignee_email'],
      validatorId: json['validator_id'],
      validatorName: json['validator_name'],
      validatorEmail: json['validator_email'],
      requesterName: json['requester_name'],
      requesterEmail: json['requester_email'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      dueDate: json['due_date'],
      images: json['images'] as String?,
    );
  }

  // Helper getter for ticket number (using id as fallback)
  String? get ticketNumber =>
      id != null ? 'TKT-${id.toString().padLeft(3, '0')}' : null;
}

// TicketComment - for comments list
class TicketComment {
  final int? id;
  final int? ticketId;
  final String? comment;
  final String? createdBy;
  final String? createdAt;
  final List<String> images;

  TicketComment({
    this.id,
    this.ticketId,
    this.comment,
    this.createdBy,
    this.createdAt,
    required this.images,
  });

  factory TicketComment.fromJson(Map<String, dynamic> json) {
    return TicketComment(
      id: json['id'],
      ticketId: json['ticket_id'],
      comment: json['comment'],
      createdBy: json['user_name'],
      createdAt: json['created_at'],
      images:
          (json['images'] as List<dynamic>?)
              ?.map((img) => img['url'] as String)
              .toList() ??
          [],
    );
  }
}
