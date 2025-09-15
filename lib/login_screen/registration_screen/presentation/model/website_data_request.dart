class WebsiteDataRequest {
  final String process;
  final String cmd;

  WebsiteDataRequest({required this.process, required this.cmd});

  WebsiteDataRequest copyWith({String? process, String? cmd}) =>
      WebsiteDataRequest(
        process: process ?? this.process,
        cmd: cmd ?? this.cmd,
      );

  factory WebsiteDataRequest.fromJson(Map<String, dynamic> json) =>
      WebsiteDataRequest(process: json["process"], cmd: json["cmd"]);

  Map<String, dynamic> toJson() => {"process": process, "cmd": cmd};
}
