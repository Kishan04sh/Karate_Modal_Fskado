class PendingStudentResponse {
  final bool success;
  final String message;
  final List<PendingStudent> data;

  PendingStudentResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PendingStudentResponse.fromJson(Map<String, dynamic> json) {
    return PendingStudentResponse(
      success: json['success'],
      message: json['message'],
      data: List<PendingStudent>.from(
        json['data'].map((x) => PendingStudent.fromJson(x)),
      ),
    );
  }
}

class PendingStudent {
  final int studentId;
  final String name;
  final String contactNo;
  final String? lastPaidTill;

  PendingStudent({
    required this.studentId,
    required this.name,
    required this.contactNo,
    this.lastPaidTill,
  });

  factory PendingStudent.fromJson(Map<String, dynamic> json) {
    return PendingStudent(
      studentId: int.tryParse(json['student_id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      contactNo: json['contact_no']?.toString() ?? '',
      lastPaidTill: json['last_paid_till']?.toString(),
    );
  }
}
