class HostingRequest {
  final String process;
  final String cmd;
  final String domainName;

  HostingRequest({
    required this.process,
    required this.cmd,
    required this.domainName,
  });

  HostingRequest copyWith({String? process, String? cmd, String? domainName}) =>
      HostingRequest(
        process: process ?? this.process,
        cmd: cmd ?? this.cmd,
        domainName: domainName ?? this.domainName,
      );

  factory HostingRequest.fromJson(Map<String, dynamic> json) => HostingRequest(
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
