

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/FeeController.dart';
import '../Utility/ShimmerWidget.dart';
import '../Widget/billScreen.dart';

class AdminTransactionScreen extends StatefulWidget {
  const AdminTransactionScreen({super.key});

  @override
  State<AdminTransactionScreen> createState() => _AdminTransactionScreenState();
}

class _AdminTransactionScreenState extends State<AdminTransactionScreen> {
  final FeeController controller = Get.put(FeeController());
  final RxString searchQuery = ''.obs;

  @override
  void initState() {
    super.initState();
    controller.fetchAdminTransactions();
  }

  Future<void> _onRefresh() async {
    await controller.fetchAdminTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: const Text(
          "Admin Transactions",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: TextField(
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: "Search by student or branch...",
                hintStyle: TextStyle(color: Colors.grey[600]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                filled: true,
                fillColor: Colors.blueGrey.shade50,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.blue.shade100),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
                ),
              ),
              onChanged: (val) => searchQuery.value = val.toLowerCase(),
            ),
          ),

          Expanded(
            child: Obx(() {
              final filtered = controller.adminTransactions.where((receipt) {
                final student = '${receipt.student.name} ${receipt.student.surname}'.toLowerCase();
                final branch = receipt.student.branchName.toLowerCase();
                return student.contains(searchQuery.value) || branch.contains(searchQuery.value);
              }).toList();

              if (controller.isLoading.value) return const ShimmerWidget();

              return RefreshIndicator(
                onRefresh: _onRefresh,
                color: Colors.blue.shade800,
                child: filtered.isEmpty
                    ? Center(
                  child: Text(
                    "🚫 No transactions found.",
                    style: TextStyle(fontSize: 16, color: Colors.grey[800], fontWeight: FontWeight.w600),
                  ),
                )
                    : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final receipt = filtered[index];
                    return _buildTransactionCard(receipt);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(receipt) {
    return GestureDetector(
      onTap: () => Get.to(() => BillScreen(receipt: receipt)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blueGrey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300.withOpacity(0.5),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Name
            Text(
              '${receipt.student.name} ${receipt.student.surname}'.toUpperCase(),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),

            // 📍 Branch
            _infoRow(Icons.location_city_rounded, 'Branch', receipt.student.branchName, Colors.teal.shade600),

            const SizedBox(height: 4),

            // 🧾 Receipt #
            _infoRow(Icons.receipt, 'Receipt ID', receipt.receiptId.toString(), Colors.orange.shade400),

            const SizedBox(height: 4),

            // 💳 Payment Mode
            _infoRow(Icons.credit_card, 'Payment Mode', receipt.paymentMode, Colors.blue.shade400),

            const SizedBox(height: 12),

            // 💵 Amount + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.currency_rupee, size: 18, color: Colors.green.shade800),
                    const SizedBox(width: 4),
                    Text(
                      '${receipt.paidAmount}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.green.shade800,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "PAID",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, Color iconColor) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            "$label: $value",
            style: const TextStyle(fontSize: 13.5, color: Colors.black54),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
