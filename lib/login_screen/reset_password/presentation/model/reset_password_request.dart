class ResetPasswordRequest {
  final String cmd;
  final String process;
  final String newPassword;
  final String confirmPassword;
  final String otpCode;
  final String email; // Added email field

  ResetPasswordRequest({
    required this.cmd,
    required this.process,
    required this.newPassword,
    required this.confirmPassword,
    required this.otpCode,
    required this.email, // Required email parameter
  });

  ResetPasswordRequest copyWith({
    String? cmd,
    String? process,
    String? newPassword,
    String? confirmPassword,
    String? otpCode,
    String? email,
  }) => ResetPasswordRequest(
    cmd: cmd ?? this.cmd,
    process: process ?? this.process,
    newPassword: newPassword ?? this.newPassword,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    otpCode: otpCode ?? this.otpCode,
    email: email ?? this.email,
  );

  factory ResetPasswordRequest.fromJson(Map<String, dynamic> json) =>
      ResetPasswordRequest(
        cmd: json["cmd"],
        process: json["process"],
        newPassword: json["new_password"],
        confirmPassword: json["confirm_password"],
        otpCode: json["otp_code"],
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
    "cmd": cmd,
    "process": process,
    "new_password": newPassword,
    "confirm_password": confirmPassword,
    "otp_code": otpCode,
    "email": email, // Include email in JSON
  };
}
