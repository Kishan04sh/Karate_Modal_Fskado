
class Student {
  final int id;
  final String enrollNo;
  final String admissionDate;
  final String surname;
  final String name;
  final String fatherName;
  final String motherName;
  final String occupation;
  final int branchId;
  final int beltId;
  final String gender;
  final String dob;
  final String aadharNo;
  final String contactNo;
  final String telNo;
  final String email;
  final String height;
  final String weight;
  final String bloodGroup;
  final String address;
  final String disability;
  final String referenceBy;
  final String experience;
  final String whatsapp;
  final String school;
  final String studentPhoto;
  final String? pdForm;
  final String? experienceFile;
  final int status;
  final String createdAt;
  final String updatedAt;

  // ✅ New fields
  final String? branchName;
  final String? beltName;
  final String? beltFee;
  final String? beltColor;

  Student({
    required this.id,
    required this.enrollNo,
    required this.admissionDate,
    required this.surname,
    required this.name,
    required this.fatherName,
    required this.motherName,
    required this.occupation,
    required this.branchId,
    required this.beltId,
    required this.gender,
    required this.dob,
    required this.aadharNo,
    required this.contactNo,
    required this.telNo,
    required this.email,
    required this.height,
    required this.weight,
    required this.bloodGroup,
    required this.address,
    required this.disability,
    required this.referenceBy,
    required this.experience,
    required this.whatsapp,
    required this.school,
    required this.studentPhoto,
    required this.pdForm,
    required this.experienceFile,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.branchName,
    this.beltName,
    this.beltFee,
    this.beltColor,
  });


  // factory Student.fromJson(Map<String, dynamic> json) {
  //   return Student(
  //     id: json['id'] ?? 0,
  //     enrollNo: json['enroll_no']?.toString() ?? '',
  //     admissionDate: json['admission_date']?.toString() ?? '',
  //     surname: json['surname']?.toString() ?? '',
  //     name: json['name']?.toString() ?? '',
  //     fatherName: json['father_name']?.toString() ?? '',
  //     motherName: json['mother_name']?.toString() ?? '',
  //     occupation: json['occupation']?.toString() ?? '',
  //     branchId: json['branch_id'] ?? 0,
  //     beltId: json['belt_id'] ?? 0,
  //     gender: json['gender']?.toString() ?? '',
  //     dob: json['dob']?.toString() ?? '',
  //     aadharNo: json['aadhar_no']?.toString() ?? '',
  //     contactNo: json['contact_no']?.toString() ?? '',
  //     telNo: json['tel_no']?.toString() ?? '',
  //     email: json['email']?.toString() ?? '',
  //     height: json['height']?.toString() ?? '',
  //     weight: json['weight']?.toString() ?? '',
  //     bloodGroup: json['blood_group']?.toString() ?? '',
  //     address: json['address']?.toString() ?? '',
  //     disability: json['disability']?.toString() ?? '',
  //     referenceBy: json['reference_by']?.toString() ?? '',
  //     experience: json['experience']?.toString() ?? '',
  //     whatsapp: json['whatsapp']?.toString() ?? '',
  //     school: json['school']?.toString() ?? '',
  //     studentPhoto: json['student_photo']?.toString() ?? '',
  //     pdForm: json['pd_form']?.toString(),
  //     experienceFile: json['experience_file']?.toString(),
  //     status: json['status'] ?? 0,
  //     createdAt: json['created_at']?.toString() ?? '',
  //     updatedAt: json['updated_at']?.toString() ?? '',
  //     branchName: json['branch_name']?.toString(),
  //     beltName: json['belt_name']?.toString(),
  //     beltFee: json['belt_fee']?.toString(),
  //     beltColor: json['belt_color']?.toString(),
  //   );
  // }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: int.tryParse(json['id'].toString()) ?? 0,
      enrollNo: json['enroll_no']?.toString() ?? '',
      admissionDate: json['admission_date']?.toString() ?? '',
      surname: json['surname']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      fatherName: json['father_name']?.toString() ?? '',
      motherName: json['mother_name']?.toString() ?? '',
      occupation: json['occupation']?.toString() ?? '',
      branchId: int.tryParse(json['branch_id'].toString()) ?? 0,
      beltId: int.tryParse(json['belt_id'].toString()) ?? 0,
      gender: json['gender']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
      aadharNo: json['aadhar_no']?.toString() ?? '',
      contactNo: json['contact_no']?.toString() ?? '',
      telNo: json['tel_no']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      height: json['height']?.toString() ?? '',
      weight: json['weight']?.toString() ?? '',
      bloodGroup: json['blood_group']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      disability: json['disability']?.toString() ?? '',
      referenceBy: json['reference_by']?.toString() ?? '',
      experience: json['experience']?.toString() ?? '',
      whatsapp: json['whatsapp']?.toString() ?? '',
      school: json['school']?.toString() ?? '',
      studentPhoto: json['student_photo']?.toString() ?? '',
      pdForm: json['pd_form']?.toString(),
      experienceFile: json['experience_file']?.toString(),
      status: int.tryParse(json['status'].toString()) ?? 0,
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      branchName: json['branch_name']?.toString(),
      beltName: json['belt_name']?.toString(),
      beltFee: json['belt_fee']?.toString(),
      beltColor: json['belt_color']?.toString(),
    );
  }



  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'enroll_no': enrollNo,
      'admission_date': admissionDate,
      'surname': surname,
      'name': name,
      'father_name': fatherName,
      'mother_name': motherName,
      'occupation': occupation,
      'branch_id': branchId,
      'belt_id': beltId,
      'gender': gender,
      'dob': dob,
      'aadhar_no': aadharNo,
      'contact_no': contactNo,
      'tel_no': telNo,
      'email': email,
      'height': height,
      'weight': weight,
      'blood_group': bloodGroup,
      'address': address,
      'disability': disability,
      'reference_by': referenceBy,
      'experience': experience,
      'whatsapp': whatsapp,
      'school': school,
      'student_photo': studentPhoto,
      'pd_form': pdForm,
      'experience_file': experienceFile,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'branch_name': branchName,
      'belt_name': beltName,
      'belt_fee': beltFee,
      'belt_color': beltColor,
    };
  }



}
