class RefreshDataRequest {
  final String process;
  final String cmd;

  RefreshDataRequest({required this.process, required this.cmd});

  RefreshDataRequest copyWith({String? process, String? cmd}) =>
      RefreshDataRequest(
        process: process ?? this.process,
        cmd: cmd ?? this.cmd,
      );

  factory RefreshDataRequest.fromJson(Map<String, dynamic> json) =>
      RefreshDataRequest(process: json["process"], cmd: json["cmd"]);

  Map<String, dynamic> toJson() => {"process": process, "cmd": cmd};
}
