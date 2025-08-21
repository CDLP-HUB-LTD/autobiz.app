class RecentHistoryRequest {
  final String process;
  final String cmd;

  RecentHistoryRequest({required this.process, required this.cmd});

  RecentHistoryRequest copyWith({String? process, String? cmd}) =>
      RecentHistoryRequest(
        process: process ?? this.process,
        cmd: cmd ?? this.cmd,
      );

  factory RecentHistoryRequest.fromJson(Map<String, dynamic> json) =>
      RecentHistoryRequest(process: json["process"], cmd: json["cmd"]);

  Map<String, dynamic> toJson() => {"process": process, "cmd": cmd};
}
