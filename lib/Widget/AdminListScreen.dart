
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/SuperAdminController.dart';
import '../Controller/BranchController.dart';
import '../Utility/DialogHelper.dart';
import '../Utility/ShimmerWidget.dart';
import '../Constant/Constant.dart';

class AdminListScreen extends StatelessWidget {
  const AdminListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SuperAdminController());

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Admin List Screen",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 19),
        ),
        backgroundColor: Colors.deepPurple.shade700,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const ShimmerWidget();
        }

        if (controller.adminList.isEmpty) {
          return Center(
            child: Text(
              "No admins available.",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[900], fontSize: 16),
            ),
          );
        }

        return Column(
          children: [

            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search admin by name or email...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: controller.searchAdmin,
              ),
            ),
            const SizedBox(height: 8),


     /// @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@2

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  controller.fetchAdmins();
                },
                child: Obx(() {

                  if (controller.filteredList.isEmpty) {
                    return Center(child: Text("No matching admins found.",style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[900], fontSize: 16),)
                    );
                  }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      itemCount: controller.filteredList.length,
                      itemBuilder: (context, index) {
                        final admin = controller.filteredList[index];
                        final isActive = admin.status == "Active";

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
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 5,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// Top Row
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: Colors.deepPurple.shade400,
                                    child: Text(
                                      admin.adminName[0].toUpperCase(),
                                      style: const TextStyle(color: Colors.white, fontSize: 18),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          admin.adminName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700, fontSize: 16),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          admin.adminEmail,
                                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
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
                                          title: "Delete ${admin.adminName} ?",
                                          message: "Are you sure you want to delete this admin? This action cannot be undone.",
                                          confirmText: "Delete",
                                          cancelText: "Cancel",
                                          confirmColor: Colors.red,
                                          icon: Icons.delete_forever,
                                          iconBgColor: const Color(0xFFFFEAEA),
                                          onConfirm: () {
                                            controller.deleteAdmin(admin.adminId);
                                          },
                                        );
                                      } else if (value == 'assign') {
                                        final BranchController branchController = Get.put(BranchController());
                                        branchController.clearSelectedBranches();
                                        branchController.getAvailableBranchesList();
                                        showAssignBranchDialog(admin.adminId);
                                      }
                                    },

                                    itemBuilder: (context) => [

                                      const PopupMenuItem(
                                        value: 'assign',
                                        child: Row(
                                          children: [
                                            Icon(Icons.assignment_ind, color: Colors.blue),
                                            SizedBox(width: 8),
                                            Text("Assign Branches"),
                                          ],
                                        ),
                                      ),

                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete, color: Colors.red),
                                            SizedBox(width: 8),
                                            Text("Delete Admin"),
                                          ],
                                        ),
                                      ),
                                    ],
                                    icon: Icon(Icons.more_vert, color: Colors.grey[800]),
                                  ),

                                ],
                              ),

/// *******************************************************
                              const SizedBox(height: 12),

                              /// Contact and Date
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _iconText(Icons.phone, admin.mobileNo),
                                  _iconText(Icons.calendar_today, formatDateTime(admin.createdOn)),

                                ],
                              ),

                              const SizedBox(height: 12),

                              /// Status Section
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isActive ? Colors.green.shade300 : Colors.red.shade300,),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.sync_alt, color: Colors.deepPurple, size: 20),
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
                                        controller.toggleStatus(admin);
                                      },
                                    ),
                                  ],
                                ),
                              ),


                              const SizedBox(height: 10),

           /// Branches Section 👇👇👇👇 ***************************************
                              if (admin.branches.isNotEmpty) ...[
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(0.1),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                    border: Border.all(color: Colors.blue.shade200),
                                  ),
                                  child: ExpansionTile(
                                    tilePadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                                    collapsedBackgroundColor: Colors.blue.shade50,
                                    title: Row(
                                      children: [
                                        Icon(Icons.store, color: Colors.blue[800]),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Assigned Branches (${admin.branches.length})",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue[800],
                                          ),
                                        ),
                                      ],
                                    ),
                                    childrenPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    children: admin.branches.map((branch) {
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.withOpacity(0.05),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                          border: Border.all(color: Colors.grey.shade200),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.location_on, color: Colors.teal, size: 20),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    branch.branchName,
                                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    branch.location,
                                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ] else ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.red.shade200),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.red.withOpacity(0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.warning_amber_rounded, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text(
                                        "No branches assigned.",
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],


                              /// *****************************************


                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
                )
              ),
            ),
          ],
        );
      }),
    );
  }

  /// Custom Icon with Text Widget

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
