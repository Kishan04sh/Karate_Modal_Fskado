
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../Modal/AdminModal.dart';
import '../Utility/Api.dart';
import '../Utility/AppSnackbar.dart';

class SuperAdminController extends GetxController {
  var adminList = <Admin>[].obs;
  var filteredList = <Admin>[].obs;
  var isLoading = false.obs;
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  var oldObscure = true.obs;
  var newObscure = true.obs;
  var confirmObscure = true.obs;
  final formKey = GlobalKey<FormState>();
  final box = GetStorage();
  late bool isSuperAdmin;

  @override
  void onInit() {
    isSuperAdmin = (box.read('isSuperAdmin')?.toString().toLowerCase() ?? '') == 'yes';
    print("✅ Is Super Admin: $isSuperAdmin");
    if (isSuperAdmin) {
      fetchAdmins();
    }
    super.onInit();
  }

  /// **********************************************✅ Fetch all admins
  void fetchAdmins() async {
    if (!isSuperAdmin) {
      print("❌ Admin is not Super Admin, skipping fetch.");
      return;
    }
    isLoading.value = true;
    try {
      final list = await Api.loadAdminsList();
      adminList.assignAll(list);
      filteredList.assignAll(list);
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ********************************************************** ✅ Toggle status (active <-> inactive)

  void toggleStatus(Admin admin) async {
    final newStatus = admin.status == 'Active' ? 'Inactive' : 'Active';
    try {
      final res = await Api.updateAdminStatus(admin.adminId, newStatus);
      final message = res['message'].toString();

      if (res['success'] == true) {
        fetchAdmins(); // Refresh after change
        AppSnackbar.show(title: "Success", message: "Status updated Successfully", type: SnackbarType.success);
      } else {
        AppSnackbar.show(title: "Error", message: message, type: SnackbarType.error);
        throw Exception(message);
      }
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }

  /// ✅ Delete admin
  void deleteAdmin(String adminId) async {
    try {
      final res = await Api.deleteAdmin(adminId);
      final message = res['message'].toString();

      if (res['success'] == true) {
        fetchAdmins(); // Refresh after deletion
        AppSnackbar.show(title: "Deleted", message: "Admin deleted Successfully", type: SnackbarType.success);
      } else {
        AppSnackbar.show(title: "Error", message: message, type: SnackbarType.error);
        throw Exception(message);
      }
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }


  /// *****************************************8 change password

  Future<void> changePassword() async {
    if (!formKey.currentState!.validate()) return;

    final oldPass = oldPasswordController.text.trim();
    final newPass = newPasswordController.text.trim();
    final confirmPass = confirmPasswordController.text.trim();

    isLoading.value = true;

    try {
      final res = await Api.changePassword(oldPass, newPass, confirmPass);
      final message = res['message'].toString();
      if (res['success'] == true) {
        AppSnackbar.show(
          title: "Password Changed",
          message: "Your password has been updated successfully.",
          type: SnackbarType.success,
        );

        oldPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
      } else {
        AppSnackbar.show(
          title: "Error",
          message: message,
          type: SnackbarType.error,
        );
      }
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }


  /// ✅ Search admins **************************************************************
  void searchAdmin(String query) {
    if (query.isEmpty) {
      filteredList.assignAll(adminList);
    } else {
      final lowerQuery = query.toLowerCase();
      filteredList.assignAll(
        adminList.where((admin) =>
        admin.adminName.toLowerCase().contains(lowerQuery) ||
            admin.adminEmail.toLowerCase().contains(lowerQuery)),
      );
    }
  }


  /// *************************************************************** add admin controller
  Future<bool> addAdmin({
    required String name,
    required String email,
    required String password,
    required String mobile,
    required String gender,
  }) async {
    try {
      final res = await Api().addAdmin(
        name: name,
        email: email,
        password: password,
        mobile: mobile,
        gender: gender,
      );

      final message = res['message'].toString(); // Ensure it's a String

      if (res['success'] == true) {
        fetchAdmins();
        print("✅ Admin Added Successfully");
        AppSnackbar.show(title: "Success", message: message, type: SnackbarType.success);
        return true;
      } else {
        print("❌ Admin Add Error: $message");
        AppSnackbar.show(title: "Error", message: message, type: SnackbarType.error);
        return false;
      }
    } catch (e) {
      print("❌ Exception: ${e.toString()}");
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
      return false;
    }
  }




/// ****************************************************************************





}
