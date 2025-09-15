class VerifyEmailRequest {
  final String cmd;
  final String process;
  final int otpCode;

  VerifyEmailRequest({
    required this.cmd,
    required this.process,
    required this.otpCode,
  });

  VerifyEmailRequest copyWith({String? cmd, String? process, int? otpCode}) =>
      VerifyEmailRequest(
        cmd: cmd ?? this.cmd,
        process: process ?? this.process,
        otpCode: otpCode ?? this.otpCode,
      );

  factory VerifyEmailRequest.fromJson(Map<String, dynamic> json) =>
      VerifyEmailRequest(
        cmd: json["cmd"],
        process: json["process"],
        otpCode: json["otp_code"],
      );

  Map<String, dynamic> toJson() => {
    "cmd": cmd,
    "process": process,
    "otp_code": otpCode,
  };
}
