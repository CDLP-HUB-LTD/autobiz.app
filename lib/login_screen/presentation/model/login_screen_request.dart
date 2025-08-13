class LoginScreenRequest {
  final String process;
  final String cmd;
  final String username;
  final String password;

  LoginScreenRequest({
    required this.process,
    required this.cmd,
    required this.username,
    required this.password,
  });

  LoginScreenRequest copyWith({
    String? process,
    String? cmd,
    String? username,
    String? password,
  }) => LoginScreenRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    username: username ?? this.username,
    password: password ?? this.password,
  );

  factory LoginScreenRequest.fromJson(Map<String, dynamic> json) =>
      LoginScreenRequest(
        process: json["process"],
        cmd: json["cmd"],
        username: json["username"],
        password: json["password"],
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "username": username,
    "password": password,
  };
}
