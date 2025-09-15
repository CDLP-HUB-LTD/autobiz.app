class RegistrationScreenRequest {
  final String cmd;
  final String process;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String passConfirmation;
  final String phone;
  final String country;
  final String refBy;
  final String authType;

  RegistrationScreenRequest({
    required this.cmd,
    required this.process,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.passConfirmation,
    required this.phone,
    required this.country,
    required this.refBy,
    required this.authType,
  });

  factory RegistrationScreenRequest.fromJson(Map<String, dynamic> json) =>
      RegistrationScreenRequest(
        cmd: json["cmd"],
        process: json["process"],
        username: json["username"],
        email: json["email"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        passConfirmation: json["pass_confirmation"],
        phone: json["phone"],
        country: json["country"],
        refBy: json["ref_by"],
        authType: json["auth_type"],
      );

  /// ✅ Use this for APIs that expect JSON
  Map<String, dynamic> toJson() => {
    "cmd": cmd,
    "process": process,
    "username": username,
    "email": email,
    "first_name": firstName,
    "last_name": lastName,
    "pass_confirmation": passConfirmation,
    "phone": phone,
    "country": country,
    "ref_by": refBy,
    "auth_type": authType,
  };

  /// ✅ Use this for APIs that expect x-www-form-urlencoded (like Postman)
  Map<String, dynamic> toFormData() => {
    "cmd": cmd,
    "process": process,
    "username": username,
    "email": email,
    "first_name": firstName,
    "last_name": lastName,
    "pass_confirmation": passConfirmation,
    "phone": phone,
    "country": country,
    "ref_by": refBy,
    "auth_type": authType,
  };
}
