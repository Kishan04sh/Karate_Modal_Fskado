import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:karatemodal/Utility/ShimmerWidget.dart';
import '../Controller/FeeController.dart';
import '../Utility/DialogHelper.dart';

class FeeStructureScreen extends StatefulWidget {
  const FeeStructureScreen({super.key});

  @override
  State<FeeStructureScreen> createState() => _FeeStructureScreenState();
}

class _FeeStructureScreenState extends State<FeeStructureScreen> {
  final controller = Get.put(FeeController());

  Future<void> _refreshData() async {
    await controller.fetchFeeStructuresByAdmin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        title: const Text(
          "💰 Fee Structures",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 19),
        ),
        backgroundColor: Colors.blue[900],
        elevation: 3,
        iconTheme: const IconThemeData(color: Colors.white),
      ),



      // ✅ Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showAddOrEditFeeStructureDialog();
        },
        backgroundColor: Colors.red,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Add Fee",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 5,
      ),


  /// ****************************************************************

      body: Obx(() {
        if (controller.isLoading.value) {
          return const ShimmerWidget();
        }

        return RefreshIndicator(
          onRefresh: _refreshData,
          color: Colors.blue,
          backgroundColor: Colors.white,
          child: controller.feeStructures.isEmpty
              ? ListView(
            children: const [
              SizedBox(height: 100),
              Center(
                child: Text(
                  "🚫 No Fee Structures Found",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          )
              : ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: controller.feeStructures.length,
            itemBuilder: (context, index) {
              final fee = controller.feeStructures[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                margin: const EdgeInsets.symmetric(vertical: 5),
                padding: const EdgeInsets.all(13),
                child: GestureDetector(
                  onLongPress: (){
                    DialogHelper.showConfirmationDialog(
                      title: "Delete ${fee.duration} ?",
                      message: "Are you sure you want to delete this admin? This action cannot be undone.",
                      confirmText: "Delete",
                      cancelText: "Cancel",
                      confirmColor: Colors.red,
                      icon: Icons.delete_forever,
                      iconBgColor: const Color(0xFFFFEAEA),
                      onConfirm: () {
                        print("id ${fee.id} ${fee.branchId}");
                        controller.deleteFeeStructure(fee.id);
                        },
                    );

                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Title: Branch
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: Colors.indigo,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.location_city, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              fee.branchName.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                          ),

                          IconButton(onPressed: (){
                            showAddOrEditFeeStructureDialog(fee:fee);
                          }, icon: const Icon(Icons.edit_location_outlined,size: 25,color: Colors.red,))

                        ],
                      ),


                      const Divider(height: 24, thickness: 1.2),

                      _buildRow(Icons.calendar_month, "Duration", fee.duration),
                      _buildRow(Icons.attach_money, "Amount", "₹${fee.amount.toStringAsFixed(2)}", iconColor: Colors.green),
                      _buildRow(Icons.discount, "Discount", "₹${fee.discount.toStringAsFixed(2)}", iconColor: Colors.orange),
                      _buildRow(Icons.verified_user, "Admin", fee.createdByAdmin, iconColor: Colors.deepPurple),
                      _buildRow(Icons.access_time_filled, "Created On", fee.createdAt, iconColor: Colors.teal),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildRow(IconData icon, String label, String value, {Color iconColor = Colors.grey}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 10),
          SizedBox(
            width: 85,
            child: Text(
              "$label:",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }




}
