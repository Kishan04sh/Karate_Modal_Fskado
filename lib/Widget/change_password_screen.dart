import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../Controller/SuperAdminController.dart';

class ChangePasswordDialog extends StatelessWidget {
  const ChangePasswordDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SuperAdminController());

    Widget buildPasswordField({
      required String label,
      required TextEditingController textController,
      required RxBool isObscure,
      required IconData prefixIcon,
      required String? Function(String?) validator,
    }) {
      return Obx(() => TextFormField(
        controller: textController,
        obscureText: isObscure.value,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(prefixIcon),
          suffixIcon: IconButton(
            icon: Icon(isObscure.value ? LucideIcons.eye : LucideIcons.eyeOff),
            onPressed: () => isObscure.value = !isObscure.value,
          ),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        ),
      ));
    }

    return Dialog(
      backgroundColor: Colors.white,
      elevation: 10,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: SingleChildScrollView(
          child: Form(
            key: controller.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.keyRound, size: 40, color: Colors.deepPurple),
                const SizedBox(height: 10),
                const Text(
                  "Change Password",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 25),

                /// Old Password
                buildPasswordField(
                  label: "Old Password",
                  textController: controller.oldPasswordController,
                  isObscure: controller.oldObscure,
                  prefixIcon: LucideIcons.lock,
                  validator: (value) =>
                  value == null || value.isEmpty ? "Enter old password" : null,
                ),

                const SizedBox(height: 15),

                /// New Password
                buildPasswordField(
                  label: "New Password",
                  textController: controller.newPasswordController,
                  isObscure: controller.newObscure,
                  prefixIcon: LucideIcons.bookKey,
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Enter new password";
                    if (value.length < 4) return "Minimum 6 characters required";
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                /// Confirm Password
                buildPasswordField(
                  label: "Confirm Password",
                  textController: controller.confirmPasswordController,
                  isObscure: controller.confirmObscure,
                  prefixIcon: LucideIcons.shieldCheck,
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Confirm your password";
                    if (value != controller.newPasswordController.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 25),

                /// Submit Button
                Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: controller.isLoading.value
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(LucideIcons.save, color: Colors.white),
                    label: Text(
                      controller.isLoading.value ? "Please wait..." : "Update Password",
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.changePassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                )),

                const SizedBox(height: 10),

                /// Close Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.clear_rounded, color: Colors.red),
                    label: const Text(
                      "Cancel",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
