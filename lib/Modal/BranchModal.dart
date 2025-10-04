class BranchResponse {
  final bool success;
  final String message;
  final List<Branch> data;

  BranchResponse({required this.success, required this.message, required this.data});

  factory BranchResponse.fromJson(Map<String, dynamic> json) {
    return BranchResponse(
      success: json['success'],
      message: json['message'],
      data: List<Branch>.from(json['data'].map((x) => Branch.fromJson(x))),
    );
  }
}

class Branch {
  final int id;
  final String branchName;
  final String location;
  final String? createdAt;   // ✅ Make nullable

  Branch({
    required this.id,
    required this.branchName,
    required this.location,
    this.createdAt,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      // id: json['id'],
      id: int.tryParse(json['id'].toString()) ?? 0,
      branchName: json['branch_name'] ?? '',
      location: json['location'] ?? '',
      createdAt: json['created_at'],  // ✅ Now optional
    );
  }
}
