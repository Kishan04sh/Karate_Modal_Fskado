

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../Controller/SuperAdminController.dart';

class AddAdminScreen extends StatefulWidget {
  const AddAdminScreen({super.key});

  @override
  State<AddAdminScreen> createState() => _AddAdminScreenState();
}

class _AddAdminScreenState extends State<AddAdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final mobileController = TextEditingController();
  String selectedGender = 'Male';
  bool isSubmitting = false;

  final controller = Get.put(SuperAdminController());

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passController.dispose();
    mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text("Add Admin", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF0D47A1),
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              _cardForm(
                children: [
                  _buildInputField(
                    controller: nameController,
                    hint: "Full Name",
                    icon: Icons.person,
                  ),
                  _buildInputField(
                    controller: emailController,
                    hint: "Email Address",
                    icon: Icons.email,
                    type: TextInputType.emailAddress,
                  ),
                  _buildInputField(
                    controller: passController,
                    hint: "Password",
                    icon: Icons.lock,
                    isPassword: true,
                  ),
                  _buildInputField(
                    controller: mobileController,
                    hint: "Mobile Number",
                    icon: Icons.phone,
                    type: TextInputType.number,
                    maxLength: 10,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(10),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  _buildGenderDropdown(),
                ],
              ),
              const SizedBox(height: 30),
              isSubmitting
                  ? const CircularProgressIndicator(color: Color(0xFF0D47A1))
                  : SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.person_add, color: Colors.white),
                  label: const Text("Create Admin",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 5,
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      setState(() => isSubmitting = true);

                      final success = await controller.addAdmin(
                        name: nameController.text.trim(),
                        email: emailController.text.trim(),
                        password: passController.text.trim(),
                        mobile: mobileController.text.trim(),
                        gender: selectedGender,
                      );

                      setState(() => isSubmitting = false);

                      if (success) {
                        _formKey.currentState!.reset();
                        nameController.clear();
                        emailController.clear();
                        passController.clear();
                        mobileController.clear();
                        setState(() => selectedGender = 'Male');
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardForm({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    TextInputType type = TextInputType.text,
    bool isPassword = false,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        obscureText: isPassword,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF0D47A1)),
          filled: true,
          fillColor: Colors.grey.shade100,
          counterText: '',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF0D47A1), width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return "Enter $hint";
          if (hint.contains("Email") && !value.contains('@')) return "Enter valid email";
          if (hint.contains("Password") && value.length < 4) return "Minimum 4 characters";
          if (hint.contains("Mobile") && value.length != 10) return "Enter 10-digit mobile number";
          return null;
        },
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        value: selectedGender,
        items: ["Male", "Female", "Other"]
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        decoration: InputDecoration(
          labelText: "Select Gender",
          prefixIcon: const Icon(Icons.transgender, color: Color(0xFF0D47A1)),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF0D47A1), width: 1.5),
          ),
        ),
        onChanged: (value) => setState(() => selectedGender = value!),
        validator: (value) => value == null || value.isEmpty ? 'Select gender' : null,
      ),
    );
  }
}