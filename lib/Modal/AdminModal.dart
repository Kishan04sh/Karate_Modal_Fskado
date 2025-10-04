
import 'BranchModal.dart';

class Admin {
  final String adminId;
  final String adminName;
  final String createdBy;
  final String createdOn;
  final String? creationIp;
  final String adminEmail;
  final String gender;
  final String isSuperadmin;
  final String loginCredentialId;
  final String mobileNo;
  final String? modificationIp;
  final String? modifiedBy;
  final String? modifiedOn;
  final String? profileImgName;
  final String status;
  final List<Branch> branches;  // ✅ ✅ Added Branch List

  Admin({
    required this.adminId,
    required this.adminName,
    required this.createdBy,
    required this.createdOn,
    this.creationIp,
    required this.adminEmail,
    required this.gender,
    required this.isSuperadmin,
    required this.loginCredentialId,
    required this.mobileNo,
    this.modificationIp,
    this.modifiedBy,
    this.modifiedOn,
    this.profileImgName,
    required this.status,
    required this.branches,   // ✅ ✅
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      adminId: json['admin_id'] ?? '',
      adminName: json['admin_name'] ?? '',
      createdBy: json['created_by'] ?? '',
      createdOn: json['created_on'] ?? '',
      creationIp: json['creation_ip'],
      adminEmail: json['admin_email'] ?? '',
      gender: json['gender'] ?? '',
      isSuperadmin: json['is_superadmin'] ?? '',
      loginCredentialId: json['login_credential_id'] ?? '',
      mobileNo: json['mobile_no'] ?? '',
      modificationIp: json['modification_ip'],
      modifiedBy: json['modified_by'],
      modifiedOn: json['modified_on'],
      profileImgName: json['profile_img_name'],
      status: json['status'] ?? '',

      /// ✅ ✅ Parse Branch List
      branches: json['branches'] != null
          ? List<Branch>.from(json['branches'].map((x) => Branch.fromJson(x)))
          : [],
    );
  }
}
