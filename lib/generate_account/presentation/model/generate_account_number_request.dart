class GenerateAccountNumberRequest {
  final String process;
  final String cmd;

  GenerateAccountNumberRequest({required this.process, required this.cmd});

  GenerateAccountNumberRequest copyWith({String? process, String? cmd}) =>
      GenerateAccountNumberRequest(
        process: process ?? this.process,
        cmd: cmd ?? this.cmd,
      );

  factory GenerateAccountNumberRequest.fromJson(Map<String, dynamic> json) =>
      GenerateAccountNumberRequest(process: json["process"], cmd: json["cmd"]);

  Map<String, dynamic> toJson() => {"process": process, "cmd": cmd};
}
