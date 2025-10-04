

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:karatemodal/Utility/Api.dart';
import '../Utility/AppSnackbar.dart';

class StudentController extends GetxController {
  final formKey = GlobalKey<FormState>();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    admissionDateController.text = "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}";
  }

  // Controllers for text fields
  final studentName = TextEditingController();
  final studentSurname = TextEditingController();
  final motherName = TextEditingController();
  final fatherName = TextEditingController();
  final fatherOccupation = TextEditingController();
  final aadharCardNo = TextEditingController();
  final contactNo = TextEditingController(text: '+91');
  final telNo = TextEditingController();
  final emailId = TextEditingController();
  final heightInFeet = TextEditingController();
  final weightInKg = TextEditingController();
  final disability = TextEditingController();
  final address = TextEditingController();
  final whatsappNo = TextEditingController(text: '+91');
  final schoolCollegeName = TextEditingController();
  final referenceBy = TextEditingController();
  final dobController = TextEditingController();
  final admissionDateController = TextEditingController();

  // Dropdown Selections
  var selectedBranch = ''.obs;
  var selectedGender = ''.obs;
  var selectedBelt = ''.obs;
  var previousExperience = 'No'.obs;
  var bloodGroup = ''.obs;

  // File Uploads
  String? editingPhotoUrl;
  File? profileImage;
  String? editingStudentId; // Null for add, non-null for edit

  Future<void> pickImage(bool isProfile) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (isProfile) {
        profileImage = File(pickedFile.path);
      }
      update();
    }
  }

  void loadStudentForEdit(Map<String, dynamic> data) {
    editingStudentId = data['id']?.toString();

    studentName.text = data['name'] ?? '';
    studentSurname.text = data['surname'] ?? '';
    motherName.text = data['mother_name'] ?? '';
    fatherName.text = data['father_name'] ?? '';
    fatherOccupation.text = data['occupation'] ?? '';
    aadharCardNo.text = data['aadhar_no'] ?? '';
    contactNo.text = data['contact_no'] ?? '+91';
    telNo.text = data['tel_no'] ?? '';
    emailId.text = data['email'] ?? '';
    heightInFeet.text = data['height'] ?? '';
    weightInKg.text = data['weight'] ?? '';
    disability.text = data['disability'] ?? '';
    address.text = data['address'] ?? '';
    whatsappNo.text = data['whatsapp'] ?? '+91';
    schoolCollegeName.text = data['school'] ?? '';
    referenceBy.text = data['reference_by'] ?? '';
    dobController.text = data['dob'] ?? '';
    admissionDateController.text = data['admission_date'] ?? '';
    selectedBranch.value = data['branch_id']?.toString() ?? '';
    selectedGender.value = data['gender'] ?? '';
    selectedBelt.value = data['belt_id']?.toString() ?? '';
    previousExperience.value = data['experience'] ?? 'No';
    bloodGroup.value = data['blood_group'] ?? '';
    editingPhotoUrl = data['student_photo'];

    update();
  }

  Future<void> submitStudent() async {
    Map<String, String> requiredFields = {
      "name": studentName.text,
      "surname": studentSurname.text,
      "father_name": fatherName.text,
      "mother_name": motherName.text,
      "branch_id": selectedBranch.value,
      "belt_id": selectedBelt.value,
      "gender": selectedGender.value,
      "dob": dobController.text,
      "address": address.text,
      "contact_no": contactNo.text,
      "occupation": fatherOccupation.text,
      "aadhar_no": aadharCardNo.text,
      "email": emailId.text,
      "blood_group": bloodGroup.value,
      "disability": disability.text,
      "experience": previousExperience.value,
      "whatsapp": whatsappNo.text,
      "school": schoolCollegeName.text,
      "admission_date": admissionDateController.text,
    };

    List<String> missingFields = [];
    requiredFields.forEach((key, value) {
      if (value.trim().isEmpty) {
        missingFields.add(key.replaceAll('_', ' ').toUpperCase());
      }
    });

    if (editingStudentId == null && profileImage == null) {
      missingFields.add("PROFILE IMAGE");
    }

    if (missingFields.isNotEmpty) {
      AppSnackbar.show(
        title: "Validation Error",
        message: "Please fill required fields:\n${missingFields.join(', ')}",
        type: SnackbarType.error,
      );
      return;
    }

    try {
      var uri = Uri.parse('${Api.baseUrl}/student/save');
      var request = http.MultipartRequest('POST', uri);

      void addField(String key, String? value) {
        request.fields[key] = value?.trim() ?? '';
      }

      requiredFields.forEach((key, value) => addField(key, value));
      addField('height', heightInFeet.text);
      addField('tel_no', telNo.text);
      addField('weight', weightInKg.text);
      addField('reference_by', referenceBy.text);

      if (editingStudentId != null) {
        addField('id', editingStudentId);
      }

      // if (profileImage != null) {
      //   request.files.add(await http.MultipartFile.fromPath('student_photo', profileImage!.path));
      // }

      if (profileImage != null) {
        request.files.add(await http.MultipartFile.fromPath('student_photo', profileImage!.path));
      } else if (editingPhotoUrl != null) {
        request.fields['student_photo'] = editingPhotoUrl!;
      }


      var response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final json = jsonDecode(responseBody);

      if (response.statusCode == 200) {
        Get.back();
        clearAllFields();
        AppSnackbar.show(
          title: "Success",
          message: json['message'] ?? 'Operation successful',
          //message: editingStudentId != null ? "Student updated successfully." : "Student added successfully.",
          type: SnackbarType.success,
        );
      } else {
        AppSnackbar.show(
          title: "API Error",
          message: json['message'] ?? 'Something went wrong',
          //message: "Failed to ${editingStudentId != null ? "update" : "add"} student. Status: ${response.statusCode}",
          type: SnackbarType.error,
        );
      }
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    }
  }

  void clearAllFields() {
    studentName.clear();
    studentSurname.clear();
    motherName.clear();
    fatherName.clear();
    fatherOccupation.clear();
    aadharCardNo.clear();
    contactNo.text = '+91';
    telNo.clear();
    emailId.clear();
    heightInFeet.clear();
    weightInKg.clear();
    disability.clear();
    address.clear();
    whatsappNo.text = '+91';
    schoolCollegeName.clear();
    referenceBy.clear();
    dobController.clear();
    admissionDateController.text = "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}";
    selectedBranch.value = '';
    selectedGender.value = '';
    selectedBelt.value = '';
    previousExperience.value = 'No';
    bloodGroup.value = '';
    profileImage = null;
    editingStudentId = null;
    update();
  }
}
