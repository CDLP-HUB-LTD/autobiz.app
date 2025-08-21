class PurchaseHostingRequest {
  final String process;
  final String cmd;
  final String domainName;
  final String planName;

  PurchaseHostingRequest({
    required this.process,
    required this.cmd,
    required this.domainName,
    required this.planName,
  });

  PurchaseHostingRequest copyWith({
    String? process,
    String? cmd,
    String? domainName,
    String? planName,
  }) => PurchaseHostingRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    domainName: domainName ?? this.domainName,
    planName: planName ?? this.planName,
  );

  factory PurchaseHostingRequest.fromJson(Map<String, dynamic> json) =>
      PurchaseHostingRequest(
        process: json["process"],
        cmd: json["cmd"],
        domainName: json["domain_name"],
        planName: json["plan_name"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "domain_name": domainName,
    "plan_name": planName,
  };
}
