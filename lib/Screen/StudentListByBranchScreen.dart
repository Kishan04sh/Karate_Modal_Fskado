

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Constant/Constant.dart';
import '../Controller/AdminController.dart';
import '../Utility/DialogHelper.dart';
import '../Utility/ShimmerWidget.dart';
import '../Widget/AddStudentScreen.dart';
import '../Widget/studentAddmisstionForm.dart';

class StudentByBranchScreen extends StatefulWidget {
  final int branchId;
  const StudentByBranchScreen({super.key, required this.branchId});

  @override
  State<StudentByBranchScreen> createState() => _StudentByBranchScreenState();
}

class _StudentByBranchScreenState extends State<StudentByBranchScreen> {
  final AdminBranchController controller = Get.find<AdminBranchController>();
  RxString searchText = ''.obs;
  final TextEditingController searchTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchBranchIdToStudent(widget.branchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Student List",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 19),
        ),
        backgroundColor: Colors.blue[900],
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const ShimmerWidget();
        }

        var filteredList = controller.studentList.where((student) {
          final query = searchText.value.toLowerCase();
          return student.name.toLowerCase().contains(query) ||
              student.enrollNo.toLowerCase().contains(query) ||
              student.contactNo.toLowerCase().contains(query);
        }).toList();

        return Column(
          children: [
            /// ✅ Stylish Search Box
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.red.shade300, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: searchTextController,
                  decoration: InputDecoration(
                    hintText: "🔎 Search by Name, Enroll No, Contact...",
                    hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    prefixIcon: Icon(Icons.search, color: Colors.red.shade700),
                    suffixIcon: Obx(() {
                      return searchText.value.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.red),
                        onPressed: () {
                          searchText.value = '';
                          searchTextController.clear();
                          FocusScope.of(context).unfocus();
                        },
                      )
                          : const SizedBox.shrink();
                    }),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  onChanged: (value) {
                    searchText.value = value.trim().toLowerCase();
                  },
                ),
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  controller.fetchBranchIdToStudent(widget.branchId);
                },
                child: filteredList.isEmpty
                    ? Center(
                  child: Text(
                    "No students found.",
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                        fontSize: 16),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final student = filteredList[index];
                    final isActive = student.status == 1;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: InkWell(
                          onTap: () {
                            Get.to(() => StudentFormMobileScreen(studentData: student));
                          },

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// Avatar + Name + Enroll No
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: Colors.blue[900],
                                    child: Text(
                                      student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                                      style: const TextStyle(color: Colors.white, fontSize: 18),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${student.name} ${student.surname}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700, fontSize: 16),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Enroll No: ${student.enrollNo}",
                                          style: TextStyle(
                                              color: Colors.grey.shade600, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                          
                                   /// ***********************************************
                          
                                  PopupMenuButton<String>(
                                    color: Colors.white, // 👈 Sets the background color
                                    onSelected: (value) {
                                      if (value == 'delete') {
                                        DialogHelper.showConfirmationDialog(
                                          title: "Delete ${student.name} ?",
                                          message: "Are you sure you want to delete this student? This action cannot be undone.",
                                          confirmText: "Delete",
                                          cancelText: "Cancel",
                                          confirmColor: Colors.red,
                                          icon: Icons.delete_forever,
                                          iconBgColor: const Color(0xFFFFEAEA),
                                          onConfirm: () {
                                            controller.deleteStudent(student.id,student.branchId);
                                          },
                                        );
                                      } else if (value == 'Edit') {
                                        Get.to(() => AddStudentScreen(studentToEdit: student.toMap()));

                                      }
                                    },
                          
                                    itemBuilder: (context) => [
                          
                                      const PopupMenuItem(
                                        value: 'Edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.assignment_ind, color: Colors.blue),
                                            SizedBox(width: 8),
                                            Text("Edit Student"),
                                          ],
                                        ),
                                      ),
                          
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete, color: Colors.red),
                                            SizedBox(width: 8),
                                            Text("Delete Student"),
                                          ],
                                        ),
                                      ),
                                    ],
                                    icon: Icon(Icons.more_vert, color: Colors.grey[800]),
                                  ),
                          
                                ],
                              ),
                          
                          
                          
                          
                              const SizedBox(height: 12),
                          
                              /// Contact & Blood
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _iconText(Icons.phone, student.contactNo,),
                                  _iconText(Icons.bloodtype, student.bloodGroup),
                                ],
                              ),
                          
                              const SizedBox(height: 12),
                          
                              /// Status Section
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isActive ? Colors.green.shade300 : Colors.red.shade300,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.sync_alt,
                                            color: isActive ? Colors.green : Colors.red, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Status: ${isActive ? 'Active' : 'Inactive'}",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: isActive ? Colors.green : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                    CupertinoSwitch(
                                      value: isActive,
                                      activeColor: Colors.green,
                                      onChanged: (_) {
                                        controller.toggleStatus(student);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  /// ********************************************************

  Widget _iconText(IconData icon, String value) {
    return InkWell(
      onTap: () {
        if (icon == Icons.phone) {
          launchPhone(value);
        }
      },
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.red.shade700),
          const SizedBox(width: 5),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }



}
