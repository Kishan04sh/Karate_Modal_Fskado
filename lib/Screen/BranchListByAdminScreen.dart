import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:karatemodal/Screen/StudentListByBranchScreen.dart';
import '../Controller/AdminController.dart';
import '../Modal/BranchModal.dart';
import '../Utility/ShimmerWidget.dart';

class AdminBranchListScreen extends StatefulWidget {
  const AdminBranchListScreen({super.key});

  @override
  State<AdminBranchListScreen> createState() => _AdminBranchListScreenState();
}

class _AdminBranchListScreenState extends State<AdminBranchListScreen> {
  final AdminBranchController controller = Get.put(AdminBranchController());

  Future<void> refreshData() async {
    controller.fetchAllAssignBranches();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Admin Branch List",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 19),
        ),
        backgroundColor: Colors.green[800],
        elevation: 3,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const ShimmerWidget();
        }

        if (controller.branches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 48),
                const SizedBox(height: 12),
                Text(
                  "No Branches Assigned.",
                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800], fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: refreshData,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry"),
                )
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: refreshData,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 10),
            itemCount: controller.branches.length,
            itemBuilder: (context, index) {
              Branch branch = controller.branches[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red[700]!, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.green[50],
                    //child: const Icon(Icons.account_tree_outlined, color: Colors.white),
                    child: Text(
                      branch.branchName.isNotEmpty ? branch.branchName[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.red,fontSize: 20,fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(
                    branch.branchName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  subtitle: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        branch.location,
                        style: TextStyle(color: Colors.grey[900], fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ],
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, color: Colors.blue[700], size: 28),
                  onTap: () {
                    Get.to(()=> StudentByBranchScreen(branchId: branch.id));
                  },
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
