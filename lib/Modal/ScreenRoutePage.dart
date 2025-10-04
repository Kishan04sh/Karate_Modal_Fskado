import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:karatemodal/Screen/BranchListByAdminScreen.dart';
import 'package:karatemodal/Widget/AddStudentScreen.dart';
import '../Login_Screen.dart';
import '../Widget/AddAdminScreen.dart';
import '../Widget/AdminListScreen.dart';
import '../Widget/BeltListScreen.dart';
import '../Widget/BranchListScreen.dart';
import '../Widget/FeePendingListScreen.dart';
import '../Widget/FeeStructureScreen.dart';
import '../Widget/TopicListScreen.dart';
import '../Widget/adminTransactionScreen.dart';
import '../Widget/change_password_screen.dart';
import '../Utility/DialogHelper.dart';

class SuperAdminOption {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  SuperAdminOption(this.title, this.icon, this.color, this.onTap);
}

List<SuperAdminOption> getOptionsByUserType(String userType) {
  switch (userType.toLowerCase()) {
    case 'super admin':
      return [
        SuperAdminOption("Create Admin", Icons.person_add, Colors.blue, () {
          Get.to(() => const AddAdminScreen());
        }),

        SuperAdminOption("Admin List", Icons.list_alt, Colors.teal, () {
          Get.to(() => const AdminListScreen());
        }),

        SuperAdminOption("Change Password", Icons.password, Colors.orange, () {
          Get.dialog(const ChangePasswordDialog(), barrierDismissible: false);
        }),

        SuperAdminOption("Add Branch", Icons.add_business, Colors.green, () => showAddBranchDialog()),

        SuperAdminOption("Branch List", Icons.apartment, Colors.brown, () {
          Get.to(() => const BranchListScreen());
        }),

        SuperAdminOption("Add Belt", Icons.emoji_events, Colors.cyan, () => showAddOrEditBeltDialog()),

        SuperAdminOption("Belt List", Icons.format_list_bulleted, Colors.deepPurple, () {
          Get.to(() => const BeltListScreen());
        }),

        SuperAdminOption("Add Topics", Icons.edit, Colors.pink, () => showAddOrEditTopicDialog()),

        SuperAdminOption("Topic List", Icons.playlist_add, Colors.amber, () {
          Get.to(() => const TopicListScreen());
        }),
      ];

    case 'admin':
      return [

        SuperAdminOption("Admin Branch List", Icons.apartment, Colors.brown, () {
          Get.to(() => const AdminBranchListScreen());
        }),

        SuperAdminOption("All Belt List", Icons.format_list_bulleted, Colors.deepPurple, () {
          Get.to(() => const BeltListScreen());
        }),

        SuperAdminOption("Change Password", Icons.password, Colors.orange, () {
          Get.dialog(const ChangePasswordDialog(), barrierDismissible: false);
        }),


        // New Options Start Here
        SuperAdminOption("Save Student", Icons.person_add, Colors.teal, () {
          Get.to(() => AddStudentScreen());
        }),

        // SuperAdminOption("Fee Transaction", Icons.people, Colors.blue, () {
        //   Get.to(() => const AdminTransactionScreen());
        // }),

        SuperAdminOption(
          "Fee Transaction",
          Icons.receipt_long_rounded, // More relevant than Icons.people
          Colors.indigo.shade700,     // Professional look
              () {
            Get.to(() => const AdminTransactionScreen());
          },
        ),


        SuperAdminOption("Fee Pay Structure", Icons.payment, Colors.green, () {
          Get.to(() => const FeeStructureScreen());
        }),

        SuperAdminOption("Fee Pending List", Icons.warning, Colors.redAccent, () {
          Get.to(() => const FeePendingListScreen());
        }),

        SuperAdminOption("Exam of Student", Icons.school, Colors.indigo, () {
          //Get.to(() => const StudentExamScreen());
        }),

        SuperAdminOption("Get Student Details", Icons.info, Colors.purpleAccent, () {
          //Get.to(() => const StudentDetailsScreen());
        }),
// New Options End Here

      ];

  // ✅ Future me aur user roles (manager, trainer, etc) ke liye aur case add kar sakta hai
    default:
      return [
        SuperAdminOption("No Access", Icons.lock, Colors.red, () {
          Get.snackbar('Access Denied', 'You do not have access to any module.');
          Get.offAll(() => LoginScreen());
        }),
      ];
  }
}
