class CreateTicketRequest {
  final String process;
  final String cmd;
  final String title;
  final String description;
  final String images;

  CreateTicketRequest({
    required this.process,
    required this.cmd,
    required this.title,
    required this.description,
    required this.images,
  });

  factory CreateTicketRequest.fromJson(Map<String, dynamic> json) =>
      CreateTicketRequest(
        process: json["process"],
        cmd: json["cmd"],
        title: json["title"],
        description: json["description"],
        images: json["images"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "title": title,
    "description": description,
    "images": images,
  };
}
