class DeployFrontendRequest {
  final String process;
  final String cmd;
  final String domainName;

  DeployFrontendRequest({
    required this.process,
    required this.cmd,
    required this.domainName,
  });

  DeployFrontendRequest copyWith({
    String? process,
    String? cmd,
    String? domainName,
  }) => DeployFrontendRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    domainName: domainName ?? this.domainName,
  );

  factory DeployFrontendRequest.fromJson(Map<String, dynamic> json) =>
      DeployFrontendRequest(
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
