class GetCurrentUnitRequest {
  final String process;
  final String cmd;
  final String domainName;

  GetCurrentUnitRequest({
    required this.process,
    required this.cmd,
    required this.domainName,
  });

  GetCurrentUnitRequest copyWith({
    String? process,
    String? cmd,
    String? domainName,
  }) => GetCurrentUnitRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    domainName: domainName ?? this.domainName,
  );

  factory GetCurrentUnitRequest.fromJson(Map<String, dynamic> json) =>
      GetCurrentUnitRequest(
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
