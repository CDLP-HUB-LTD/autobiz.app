class LoginScreenRequest {
  final String process;
  final String cmd;
  final String username;
  final String password;
  final String? deviceId;

  LoginScreenRequest({
    required this.process,
    required this.cmd,
    required this.username,
    required this.password,
    this.deviceId, // Changed to deviceId
  });

  LoginScreenRequest copyWith({
    String? process,
    String? cmd,
    String? username,
    String? password,
    String? deviceId, // Changed to deviceId
  }) => LoginScreenRequest(
    process: process ?? this.process,
    cmd: cmd ?? this.cmd,
    username: username ?? this.username,
    password: password ?? this.password,
    deviceId: deviceId ?? this.deviceId, // Changed to deviceId
  );

  factory LoginScreenRequest.fromJson(Map<String, dynamic> json) =>
      LoginScreenRequest(
        process: json["process"]?.toString() ?? "",
        cmd: json["cmd"]?.toString() ?? "",
        username: json["username"]?.toString() ?? "",
        password: json["password"]?.toString() ?? "",
        deviceId: json["device_id"]?.toString(), // Changed to device_id
      );

  Map<String, dynamic> toJson() => {
    "process": process,
    "cmd": cmd,
    "username": username,
    "password": password,
    if (deviceId != null) "device_id": deviceId, // Changed to device_id
  };

  bool isValid() {
    return process.isNotEmpty &&
        cmd.isNotEmpty &&
        username.trim().isNotEmpty &&
        password.isNotEmpty;
  }

  @override
  String toString() {
    return 'LoginScreenRequest(process: $process, cmd: $cmd, username: $username, password: [HIDDEN], deviceId: ${deviceId != null ? '[TOKEN]' : 'null'})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginScreenRequest &&
        other.process == process &&
        other.cmd == cmd &&
        other.username == username &&
        other.password == password &&
        other.deviceId == deviceId;
  }

  @override
  int get hashCode {
    return process.hashCode ^
        cmd.hashCode ^
        username.hashCode ^
        password.hashCode ^
        deviceId.hashCode;
  }
}
