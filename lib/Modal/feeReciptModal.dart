class FeeReceipt {
  final String receiptId;
  final String paymentMode;
  final int monthsPaid;
  final double originalFee;
  final double discount;
  final double paidAmount;
  final String startDate;
  final String endDate;
  final String paymentDate;
  final StudentInfo student;

  FeeReceipt({
    required this.receiptId,
    required this.paymentMode,
    required this.monthsPaid,
    required this.originalFee,
    required this.discount,
    required this.paidAmount,
    required this.startDate,
    required this.endDate,
    required this.paymentDate,
    required this.student,
  });

  factory FeeReceipt.fromJson(Map<String, dynamic> json) {
    return FeeReceipt(
      receiptId: json['receipt_id']?.toString() ?? '',
      paymentMode: json['payment_mode']?.toString() ?? '',
      monthsPaid: int.tryParse(json['months_paid'].toString()) ?? 0,
      originalFee: double.tryParse(json['original_fee'].toString()) ?? 0.0,
      discount: double.tryParse(json['discount'].toString()) ?? 0.0,
      paidAmount: double.tryParse(json['paid_amount'].toString()) ?? 0.0,
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      paymentDate: json['payment_date']?.toString() ?? '',
      student: StudentInfo.fromJson(json['student']),
    );
  }

}

class StudentInfo {
  final int studentId;
  final String name;
  final String enrollNo;
  final String surname;
  final String fatherName;
  final String contactNo;
  final String whatsapp;
  final String email;
  final String qualification;
  final String image;
  final int branchId;
  final String branchName;
  final int beltId;
  final String beltName;

  StudentInfo({
    required this.studentId,
    required this.name,
    required this.enrollNo,
    required this.surname,
    required this.fatherName,
    required this.contactNo,
    required this.whatsapp,
    required this.email,
    required this.qualification,
    required this.image,
    required this.branchId,
    required this.branchName,
    required this.beltId,
    required this.beltName,
  });

  factory StudentInfo.fromJson(Map<String, dynamic> json) {
    return StudentInfo(
      studentId: int.tryParse(json['student_id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      enrollNo: json['enroll_no']?.toString() ?? '',
      surname: json['surname']?.toString() ?? '',
      fatherName: json['father_name']?.toString() ?? '',
      contactNo: json['contact_no']?.toString() ?? '',
      whatsapp: json['whatsapp']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      qualification: json['qualification']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      branchId: int.tryParse(json['branch_id'].toString()) ?? 0,
      branchName: json['branch_name']?.toString() ?? '',
      beltId: int.tryParse(json['belt_id'].toString()) ?? 0,
      beltName: json['belt_name']?.toString() ?? '',
    );
  }

}
