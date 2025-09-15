class ForgotPasswordRequest {
  final String cmd;
  final String process;
  final String email;

  ForgotPasswordRequest({
    required this.cmd,
    required this.process,
    required this.email,
  });

  ForgotPasswordRequest copyWith({
    String? cmd,
    String? process,
    String? email,
  }) => ForgotPasswordRequest(
    cmd: cmd ?? this.cmd,
    process: process ?? this.process,
    email: email ?? this.email,
  );

  factory ForgotPasswordRequest.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordRequest(
        cmd: json["cmd"],
        process: json["process"],
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
    "cmd": cmd,
    "process": process,
    "email": email,
  };
}
