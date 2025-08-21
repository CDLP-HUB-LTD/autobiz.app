class DeployBackendRequest {
  final String process;
  final String cmd;
  final String domainName;

  DeployBackendRequest({
    required this.process,
    required this.cmd,
    required this.domainName,
  });

  DeployBackendRequest copyWith({
    String? process,
    String? cmd,
    String? domainName,
  }) => DeployBackendRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    domainName: domainName ?? this.domainName,
  );

  factory DeployBackendRequest.fromJson(Map<String, dynamic> json) =>
      DeployBackendRequest(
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
