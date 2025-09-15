class CompletekycRequest {
  final String process;
  final String cmd;
  final String firstName;
  final String lastName;
  final DateTime dob;
  final String verificationMethod;
  final String? ninNumber;
  final String? ninPhone;
  final String? bvnNumber;
  final String? bvnPhone;

  CompletekycRequest({
    required this.process,
    required this.cmd,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.verificationMethod,
    this.ninNumber,
    this.ninPhone,
    this.bvnNumber,
    this.bvnPhone,
  });

  // Create from Map (for dynamic field mapping)
  factory CompletekycRequest.fromMap(Map<String, dynamic> map) {
    return CompletekycRequest(
      process: map["process"],
      cmd: map["cmd"],
      firstName: map["first_name"],
      lastName: map["last_name"],
      dob: DateTime.parse(map["dob"]),
      verificationMethod: map["verification_method"],
      ninNumber: map["nin_number"],
      ninPhone: map["nin_phone"],
      bvnNumber: map["bvn_number"],
      bvnPhone: map["bvn_phone"],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      "process": process,
      "cmd": cmd,
      "first_name": firstName,
      "last_name": lastName,
      "dob":
          "${dob.year.toString().padLeft(4, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}",
      "verification_method": verificationMethod,
    };

    // Add BVN fields if present
    if (bvnNumber != null) data["bvn_number"] = bvnNumber;
    if (bvnPhone != null) data["bvn_phone"] = bvnPhone;

    // Add NIN fields if present
    if (ninNumber != null) data["nin_number"] = ninNumber;
    if (ninPhone != null) data["nin_phone"] = ninPhone;

    return data;
  }
}
