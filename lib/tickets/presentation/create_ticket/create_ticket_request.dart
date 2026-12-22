class CreateTicketRequest {
  final String process;
  final String cmd;
  static const categories = {
    'general': 'General',
    'feature_issue': 'Feature Issue',
    'service_issue': 'Service Issue',
    'billing': 'Billing',
    'technical': 'Technical',
    'account': 'Account',
  };
  final String category;
  final String title;
  final String description;
  final String images;

  CreateTicketRequest({
    required this.process,
    required this.cmd,
    this.category = 'general',
    required this.title,
    required this.description,
    required this.images,
  });

  factory CreateTicketRequest.fromJson(Map<String, dynamic> json) =>
      CreateTicketRequest(
        process: json["process"],
        cmd: json["cmd"],
        category: json['ticket_category'] ?? 'general',
        title: json["title"],
        description: json["description"],
        images: json["images"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "ticket_category": category,
    "title": title,
    "description": description,
    "images": images,
  };
}
