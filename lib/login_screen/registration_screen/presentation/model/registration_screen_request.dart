class RegistrationScreenRequest {
  final String cmd;
  final String process;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String passConfirmation;
  //final String phone; // Always send a value, but can be empty string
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
    // this.phone = "", // Default to empty string - makes it optional
    required this.country,
    this.refBy = "", // Also default to empty string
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
        // phone: json["phone"] ?? "", // Handle null from JSON
        country: json["country"],
        refBy: json["ref_by"] ?? "", // Handle null from JSON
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
    // "phone": phone, // Will send empty string if not provided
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
    // "phone": phone, // Will send empty string if not provided
    "country": country,
    "ref_by": refBy,
    "auth_type": authType,
  };
}
