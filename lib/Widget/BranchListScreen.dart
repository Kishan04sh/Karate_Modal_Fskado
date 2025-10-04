import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Constant/Constant.dart';
import '../Controller/BranchController.dart';
import '../Utility/DialogHelper.dart';
import '../Utility/ShimmerWidget.dart';

class BranchListScreen extends StatefulWidget {
  const BranchListScreen({super.key});

  @override
  State<BranchListScreen> createState() => _BranchListScreenState();
}

class _BranchListScreenState extends State<BranchListScreen> {
  final BranchController controller = Get.put(BranchController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 3,
        backgroundColor: Colors.deepPurple.shade700,
        title: const Text(
          'Branch List',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const ShimmerWidget();
        }

        if (controller.branches.isEmpty) {
          return Center(
            child: Text(
              "No branches available.",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          );
        }

        return Column(
          children: [
            /// 🔍 Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search branch by name or location...",
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: controller.filterBranch,
              ),
            ),

            const SizedBox(height: 4),

            /// 🔄 Refreshable List
            /// List or Empty Message
            if (controller.filteredBranches.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    "No matching branches found.",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                      fontSize: 16,
                    ),
                  ),
                ),
              )
            else
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => controller.fetchAllBranches(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  itemCount: controller.filteredBranches.length,
                  itemBuilder: (context, index) {
                    final branch = controller.filteredBranches[index];

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// 🔘 Top Row with name and actions
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundColor: Colors.red.shade400,
                                  child: Text(
                                    branch.branchName[0].toUpperCase(),
                                    style: const TextStyle(color: Colors.white, fontSize: 18),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        branch.branchName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        branch.location,
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  color: Colors.white,
                                  onSelected: (value) {
                                    if (value == 'delete') {
                                      DialogHelper.showConfirmationDialog(
                                        title: "Delete ${branch.branchName}?",
                                        message: "Are you sure you want to delete this branch?",
                                        confirmText: "Delete",
                                        cancelText: "Cancel",
                                        confirmColor: Colors.red,
                                        icon: Icons.delete_forever,
                                        iconBgColor: const Color(0xFFFFEAEA),
                                        onConfirm: () {
                                          controller.deleteBranch(branch.id.toString());
                                        },
                                      );
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete, color: Colors.red),
                                          SizedBox(width: 8),
                                          Text("Delete Branch"),
                                        ],
                                      ),
                                    ),
                                  ],
                                  icon: Icon(Icons.more_vert, color: Colors.grey.shade700),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            /// 📅 Meta Info Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _iconText(Icons.location_on_outlined, branch.location),
                                _iconText(Icons.calendar_today_outlined, formatDateTime(branch.createdAt!)),
                              ],
                            ),
                          ],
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



      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddBranchDialog(),
        icon: const Icon(
          Icons.add_business_rounded,
          size: 24,
          color: Colors.white,
        ),
        label: const Text(
          "Add Branch",
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF3F51B5), // Navy Blue look
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),


    );
  }

  /// 📦 Helper Widget: Icon + Text row
  Widget _iconText(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.deepPurple.shade600),
        const SizedBox(width: 5),
        Text(value, style: const TextStyle(fontSize: 13, color: Colors.black87)),
      ],
    );
  }
}
