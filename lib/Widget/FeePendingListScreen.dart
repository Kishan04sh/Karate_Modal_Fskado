import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/AdminController.dart';
import '../Utility/DialogHelper.dart';
import '../Utility/ShimmerWidget.dart';

class FeePendingListScreen extends StatefulWidget {
  const FeePendingListScreen({super.key});

  @override
  State<FeePendingListScreen> createState() => _FeePendingListScreenState();
}

class _FeePendingListScreenState extends State<FeePendingListScreen> {
  final AdminBranchController controller = Get.put(AdminBranchController());
  final RxString searchQuery = ''.obs;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F8),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: const Text(
          "💰 Fee Pending List",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 4,
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            /// Branch Dropdown
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              return DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: "Select Branch",
                  labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  prefixIcon: const Icon(Icons.apartment_outlined, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
                items: controller.branches.map((branch) {
                  return DropdownMenuItem(
                    value: branch.id.toString(),
                    child: Text(branch.branchName, style: const TextStyle(fontSize: 14)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedBranchId.value = value;
                    controller.loadPendingStudents(value);
                    searchQuery.value = '';
                  }
                },
              );
            }),

            const SizedBox(height: 14),

            /// Search Bar
            Obx(() {
              if (controller.pendingStudents.isEmpty) return const SizedBox();
              return TextField(
                onChanged: (value) => searchQuery.value = value.toLowerCase(),
                decoration: InputDecoration(
                  hintText: "Search student...",
                  hintStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                  prefixIcon: const Icon(Icons.search, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                style: const TextStyle(fontSize: 14),
              );
            }),

            const SizedBox(height: 12),

            /// Student List
            Expanded(
              child: Obx(() {
                if (controller.isStudentLoading.value) {
                  return const ShimmerWidget();
                }

                final filtered = controller.pendingStudents.where((student) {
                  return student.name.toLowerCase().contains(searchQuery.value);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text("🎉 No pending students!",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    final branchId = controller.selectedBranchId.value;
                    if (branchId != null && branchId.isNotEmpty) {
                       controller.loadPendingStudents(branchId); // 🔁 Reload student list
                    }
                  },
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final student = filtered[index];
                      final lastPaid = student.lastPaidTill ?? "Not Available";

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 4,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5,vertical: 5),
                          child: Row(
                            children: [
                              /// Avatar
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.red.shade400,
                                child: Text(
                                  student.name[0].toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                                ),
                              ),

                              const SizedBox(width: 12),

                              /// Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    const SizedBox(height: 2),

                                    Text(student.name,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),

                                    const SizedBox(height: 3),


                                    Row(
                                      children: [
                                        const Icon(Icons.phone, size: 14, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(student.contactNo,
                                            style: const TextStyle(fontSize: 13, color: Colors.grey)),
                                      ],
                                    ),


                                    const SizedBox(height: 7),

                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.red),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        "Last Paid: $lastPaid",
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.red,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              /// Pay Button
                              ElevatedButton.icon(
                                onPressed: () {
                                  showPayFeeModal(
                                    context: context,
                                    studentId: student.studentId.toString(),  // ✅ Pass actual student ID
                                    branchId: controller.selectedBranchId.value.toString(),    // ✅ Pass actual branch ID
                                  );
                                },
                                icon: const Icon(Icons.payments_outlined, size: 16),
                                label: const Text("Pay", style: TextStyle(fontSize: 13)),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.blue.shade900,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  textStyle: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
