class GetConnectedWebsiteRequest {
  final String? process;
  final String? cmd;

  GetConnectedWebsiteRequest({this.process, this.cmd});

  GetConnectedWebsiteRequest copyWith({String? process, String? cmd}) =>
      GetConnectedWebsiteRequest(
        process: process ?? this.process,
        cmd: cmd ?? this.cmd,
      );

  factory GetConnectedWebsiteRequest.fromJson(Map<String, dynamic> json) =>
      GetConnectedWebsiteRequest(process: json["process"], cmd: json["cmd"]);

  Map<String, dynamic> toJson() => {"process": process, "cmd": cmd};
}
