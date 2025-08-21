class BuyMtnShareCountRequest {
  final String process;
  final String cmd;
  final String domainName;
  final int amount;

  BuyMtnShareCountRequest({
    required this.process,
    required this.cmd,
    required this.domainName,
    required this.amount,
  });

  BuyMtnShareCountRequest copyWith({
    String? process,
    String? cmd,
    String? domainName,
    int? amount,
  }) => BuyMtnShareCountRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    domainName: domainName ?? this.domainName,
    amount: amount ?? this.amount,
  );

  factory BuyMtnShareCountRequest.fromJson(Map<String, dynamic> json) =>
      BuyMtnShareCountRequest(
        process: json["process"],
        cmd: json["cmd"],
        domainName: json["domain_name"],
        amount: json["amount"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "domain_name": domainName,
    "amount": amount,
  };
}
