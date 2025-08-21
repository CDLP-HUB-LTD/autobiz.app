class GetHostingRequest {
  final String process;
  final String cmd;
  final String domainName;

  GetHostingRequest({
    required this.process,
    required this.cmd,
    required this.domainName,
  });

  GetHostingRequest copyWith({
    String? process,
    String? cmd,
    String? domainName,
  }) => GetHostingRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    domainName: domainName ?? this.domainName,
  );

  factory GetHostingRequest.fromJson(Map<String, dynamic> json) =>
      GetHostingRequest(
        process: json["process"],
        cmd: json["cmd"],
        domainName: json["domain_name"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "domain_name": domainName,
  };
}
