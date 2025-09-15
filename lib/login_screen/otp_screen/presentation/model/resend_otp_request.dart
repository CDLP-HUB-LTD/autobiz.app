class ResendotpRequest {
  final String cmd;
  final String process;
  final String userInfo;
  final String reason;

  ResendotpRequest({
    required this.cmd,
    required this.process,
    required this.userInfo,
    required this.reason,
  });

  ResendotpRequest copyWith({
    String? cmd,
    String? process,
    String? userInfo,
    String? reason,
  }) => ResendotpRequest(
    cmd: cmd ?? this.cmd,
    process: process ?? this.process,
    userInfo: userInfo ?? this.userInfo,
    reason: reason ?? this.reason,
  );

  factory ResendotpRequest.fromJson(Map<String, dynamic> json) =>
      ResendotpRequest(
        cmd: json["cmd"],
        process: json["process"],
        userInfo: json["user_info"],
        reason: json["reason"],
      );

  Map<String, dynamic> toJson() => {
    "cmd": cmd,
    "process": process,
    "user_info": userInfo,
    "reason": reason,
  };
}
