

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/AdminController.dart';
import '../Controller/BeltController.dart';
import '../Controller/StudentController.dart';
import '../Utility/Api.dart';

class AddStudentScreen extends StatelessWidget {
  final Map<String, dynamic>? studentToEdit;

  AddStudentScreen({super.key, this.studentToEdit});
  final studentController = Get.put(StudentController());
  final branchController = Get.put(AdminBranchController());
  final beltController = Get.put(BeltController());

  @override
  Widget build(BuildContext context) {
    // Ensure data is loaded only once for editing
    if (studentToEdit != null && studentController.editingStudentId == null) {
      studentController.loadStudentForEdit(studentToEdit!);
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
              studentToEdit != null ? "Edit Student" : "Add Student",
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.blue[900],
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),


      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: studentController.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: buildProfileImage()),

              const SizedBox(height: 20),
              buildTextField('Student\'s Name', studentController.studentName, Icons.person),
              buildTextField('Student\'s Surname', studentController.studentSurname, Icons.person_outline),
              buildTextField('Mother Name', studentController.motherName, Icons.woman),
              buildTextField('Father Name', studentController.fatherName, Icons.man),
              buildTextField('Father\'s Occupation', studentController.fatherOccupation, Icons.work),

              buildBranchDropdown(),
              buildStyledDropdown(
                label: "Gender",
                icon: Icons.transgender,
                selectedValue: studentController.selectedGender,
                items: ["Male", "Female", "Other"],
              ),
              buildBeltDropdown(),

              buildDateField('Date of Birth', studentController.dobController, Icons.cake),
              buildDateField('Admission Date', studentController.admissionDateController, Icons.date_range),

              buildTextField('Aadhar Card No', studentController.aadharCardNo, Icons.credit_card),
              buildTextField('Contact No', studentController.contactNo, Icons.phone),
              buildTextField('Tel.No', studentController.telNo, Icons.call),
              buildTextField('Email ID', studentController.emailId, Icons.email),
              buildTextField('Height in Feet', studentController.heightInFeet, Icons.height),
              buildTextField('Weight in Kg', studentController.weightInKg, Icons.monitor_weight),

              buildStyledDropdown(
                label: "Blood Group",
                icon: Icons.bloodtype,
                selectedValue: studentController.bloodGroup,
                items: ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"],
              ),

              buildTextField('Any Physical Disability', studentController.disability, Icons.accessibility),
              buildTextField('Address', studentController.address, Icons.home),
              buildTextField('Whatsapp Number', studentController.whatsappNo, Icons.whatshot_outlined),
              buildTextField('School/College Name', studentController.schoolCollegeName, Icons.school_outlined),
              buildTextField('Reference By', studentController.referenceBy, Icons.person_search),

              buildStyledDropdown(
                label: "Previous Experience",
                icon: Icons.history,
                selectedValue: studentController.previousExperience,
                items: ["Yes", "No"],
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade500, Colors.green.shade800],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: studentController.submitStudent,
                    icon: Icon(studentController.editingStudentId == null ? Icons.save : Icons.edit, color: Colors.white, size: 22),
                    label: Text(
                      studentController.editingStudentId == null ? 'Submit' : 'Update',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget buildProfileImage() {
    return GetBuilder<StudentController>(
      builder: (controller) {
        return Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue[900]!, width: 2),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey[300],
                backgroundImage: controller.profileImage != null
                    ? FileImage(controller.profileImage!)
                    : (controller.editingPhotoUrl != null && controller.editingPhotoUrl!.isNotEmpty
                    ? NetworkImage('${Api.imgUrl}${controller.editingPhotoUrl}')
                    : const AssetImage('assets/img/man.png')) as ImageProvider,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => controller.pickImage(true),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.red[600],
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildTextField(String label, TextEditingController textController, IconData icon) {
    TextInputType keyboardType;
    int? maxLength;

    if (label.toLowerCase().contains('email')) {
      keyboardType = TextInputType.emailAddress;
    } else if (label.toLowerCase().contains('contact') ||
        label.toLowerCase().contains('tel') ||
        label.toLowerCase().contains('phone') ||
        label.toLowerCase().contains('whatsapp') ||
        label.toLowerCase().contains('aadhar') ||
        label.toLowerCase().contains('weight') ||
        label.toLowerCase().contains('height')) {
      keyboardType = TextInputType.number;

      if (label.toLowerCase().contains('aadhar')) {
        maxLength = 12;
      } else if (label.toLowerCase().contains('contact') ||
          label.toLowerCase().contains('tel')) {
        maxLength = 13;
      } else if (label.toLowerCase().contains('whatsapp')) {
        maxLength = 13;  // +91 + 10 digits = 13 chars
      }
    } else if (label.toLowerCase().contains('address') ||
        label.toLowerCase().contains('disability') ||
        label.toLowerCase().contains('school')) {
      keyboardType = TextInputType.multiline;
    } else {
      keyboardType = TextInputType.text;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: textController,
        keyboardType: keyboardType,
        maxLength: maxLength,
        maxLines: (keyboardType == TextInputType.multiline) ? null : 1,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue[900]),
          filled: true,
          fillColor: Colors.grey[50],
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.blue[900]!, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Enter $label';
          }
          if (label.toLowerCase().contains('contact') ||
              label.toLowerCase().contains('tel')) {
            if (value.length != 10) {
              return '$label must be 10 digits';
            }
          }
          if (label.toLowerCase().contains('whatsapp')) {
            if (!value.startsWith('+91') || value.length != 13) {
              return 'WhatsApp number must start with +91 and be 10 digits';
            }
          }
          if (label.toLowerCase().contains('aadhar')) {
            if (value.length != 12) {
              return 'Aadhar must be 12 digits';
            }
          }
          return null;
        },
      ),
    );
  }




  Widget buildStyledDropdown({
    required String label,
    required IconData icon,
    required RxString selectedValue,
    required List<String> items,
    Color borderColor = Colors.indigo,
    Color iconColor = Colors.indigo,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Obx(() => DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
              color: borderColor, fontWeight: FontWeight.w600, fontSize: 15),
          prefixIcon: Icon(icon, color: iconColor),
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: borderColor, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        ),
        value: selectedValue.value.isEmpty ? null : selectedValue.value,
        items: items
            .map((item) => DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.grey[800]),
          ),
        ))
            .toList(),
        onChanged: (value) => selectedValue.value = value ?? '',
        validator: (value) => value == null || value.isEmpty ? 'Please select $label' : null,
        icon: Icon(Icons.arrow_drop_down, color: borderColor),
        dropdownColor: Colors.grey[100],
        style: const TextStyle(fontSize: 15, color: Colors.black),
      )),
    );
  }


  Widget buildBeltDropdown() {
    return Obx(() {
      if (beltController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: "Belt",
            labelStyle: TextStyle(color: Colors.blue[900], fontWeight: FontWeight.w600, fontSize: 15),
            prefixIcon: Icon(Icons.military_tech, color: Colors.blue[900]),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.blue[900]!, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.green, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          ),
          value: studentController.selectedBelt.value.isEmpty
              ? null
              : studentController.selectedBelt.value,
          items: beltController.beltList.map((belt) {
            return DropdownMenuItem<String>(
              value: belt.id.toString(),    // ✅ Save beltId here
              child: Text("${belt.beltLevel} ${belt.beltName}"),
            );
          }).toList(),
          onChanged: (value) {
            studentController.selectedBelt.value = value ?? '';
          },
          validator: (value) => value == null || value.isEmpty ? 'Please select Belt' : null,
          dropdownColor: Colors.grey[100],
        ),
      );
    });
  }


  Widget buildBranchDropdown() {
    return Obx(() {
      if (branchController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: "Branch",
            labelStyle: TextStyle(color: Colors.blue[900], fontWeight: FontWeight.w600, fontSize: 15),
            prefixIcon: Icon(Icons.school, color: Colors.blue[900]),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.blue[900]!, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.green, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          ),
          value: studentController.selectedBranch.value.isEmpty
              ? null
              : studentController.selectedBranch.value,
          items: branchController.branches.map((branch) {
            return DropdownMenuItem<String>(
              value: branch.id.toString(),   // ✅ Save branchId here
              child: Text(branch.branchName),
            );
          }).toList(),
          onChanged: (value) {
            studentController.selectedBranch.value = value ?? '';
          },
          validator: (value) => value == null || value.isEmpty ? 'Please select Branch' : null,
          dropdownColor: Colors.grey[100],
        ),
      );
    });
  }


  Widget buildDateField(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.blue[900], fontWeight: FontWeight.w600),
          prefixIcon: Icon(icon, color: Colors.blue[900], size: 22),
          suffixIcon: const Icon(Icons.calendar_today, color: Colors.redAccent, size: 20),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue[900]!, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue[900]!, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
        ),
        onTap: () async {
          FocusScope.of(Get.context!).requestFocus(FocusNode());
          final picked = await showDatePicker(
            context: Get.context!,
            initialDate: DateTime.now(),
            firstDate: DateTime(1990),
            lastDate: DateTime(2100),
            helpText: "Select $label",
            confirmText: "Select",
            cancelText: "Cancel",
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: Colors.green,
                    onPrimary: Colors.white,
                    onSurface: Colors.blue[900]!,
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(foregroundColor: Colors.green),
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            controller.text = "${picked.day}-${picked.month}-${picked.year}";
          }
        },
        validator: (value) => value == null || value.isEmpty ? 'Select $label' : null,
      ),
    );
  }
}
