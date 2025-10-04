class FeeStructure {
  final int id;
  final int branchId;
  final String duration;
  final double amount;
  final double discount;
  final String createdByAdmin;
  final String createdAt;
  final String branchName; // ✅ New field

  FeeStructure({
    required this.id,
    required this.branchId,
    required this.duration,
    required this.amount,
    required this.discount,
    required this.createdByAdmin,
    required this.createdAt,
    required this.branchName, // ✅ Include in constructor
  });

  factory FeeStructure.fromJson(Map<String, dynamic> json) {
    return FeeStructure(
      id: int.tryParse(json['id'].toString()) ?? 0,
      branchId: int.tryParse(json['branch_id'].toString()) ?? 0,
      duration: json['duration']?.toString() ?? '',
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      discount: double.tryParse(json['discount'].toString()) ?? 0.0,
      createdByAdmin: json['created_by_admin']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      branchName: json['branch_name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'branch_id': branchId,
      'duration': duration,
      'amount': amount.toStringAsFixed(2),
      'discount': discount.toStringAsFixed(2),
      'created_by_admin': createdByAdmin,
      'created_at': createdAt,
      'branch_name': branchName, // ✅ Include in serialization
    };
  }
}
