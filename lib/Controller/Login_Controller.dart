import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../Constant/Constant.dart';
import '../Screen/BranchListByAdminScreen.dart';
import '../Screen/SuperAdminScreen.dart';
import '../Utility/Api.dart';
import '../Utility/AppSnackbar.dart';

class LoginController extends GetxController {
  final isPasswordHidden = true.obs;
  final isLoading = false.obs;
  final userIdController = TextEditingController();
  final passwordController = TextEditingController();
  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
  }

  void togglePasswordVisibility() {
    isPasswordHidden.toggle();
  }

  void login() async {
    final email = userIdController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      AppSnackbar.show(
        title: "Error",
        message: "Please enter Email and Password",
        type: SnackbarType.error,
      );
      return;
    }

    isLoading.value = true;

    try {
      final response = await Api().login(email, password);

      if (response['success'] == true) {
        final data = response['data'];
        final token = data['token'];
        final userType = data['user_type'] ?? 'Unknown';
        final userId = data['admin_id'] ?? '';
        final userEmail = data['email'] ?? '';
        final name = data['admin_name'] ?? '';
        final isAdmin = data['is_superadmin'] ?? '';
        final isSuperAdmin = data['is_superadmin']?.toLowerCase() == 'yes';
        print("isAdmin : $isAdmin  isSuperAdmin : $isSuperAdmin");


        // Store in local storage
        box.write('isLoggedIn', true);
        box.write('token', token);
        box.write('userId', userId);
        box.write('name', name);
        box.write('userType', userType);
        box.write('userEmail', userEmail);
        box.write('isSuperAdmin', isAdmin);

        AppSnackbar.show(
          title: "Login Successful",
          message: "Welcome, $name",
          type: SnackbarType.success,
        );
        // Navigate based on role
        navigateToDashboard(isSuperAdmin);


      } else {
        AppSnackbar.show(
          title: "Login Failed",
          message: _formatErrorMessage(response['message']),
          type: SnackbarType.error,
        );

      }
    } catch (e) {
      AppSnackbar.show(
        title: "Network Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

/// ****************************************************

  String _formatErrorMessage(dynamic message) {
    if (message is Map) {
      return message.entries.map((e) {
        final val = e.value;
        if (val is List) {
          return val.map((item) => "- $item").join("\n");
        } else {
          return "- $val";
        }
      }).join("\n");
    } else {
      return message.toString();
    }
  }



}


