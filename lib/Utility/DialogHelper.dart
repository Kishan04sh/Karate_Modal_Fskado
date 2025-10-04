import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Constant/Constant.dart';
import '../Controller/AdminController.dart';
import '../Controller/BeltController.dart';
import '../Controller/BranchController.dart';
import '../Controller/FeeController.dart';
import '../Controller/TopicController.dart';
import '../Modal/BeltModal.dart';
import '../Modal/FeeModal.dart';
import '../Modal/SyllabusModel.dart';
import 'AppSnackbar.dart';

class DialogHelper {
  static Future<void> showConfirmationDialog({
    String title = 'Are you sure?',
    String message = 'This action cannot be undone.',
    String confirmText = 'Delete',
    String cancelText = 'Cancel',
    Color confirmColor = Colors.red,
    Color iconBgColor = const Color(0xFFFFF0F0),
    IconData icon = Icons.warning_amber_rounded,
    VoidCallback? onConfirm,
  }) async {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Section
              CircleAvatar(
                radius: 32,
                backgroundColor: iconBgColor,
                child: Icon(icon, size: 40, color: confirmColor),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 10),

              // Message
              Text(
                message,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Cancel Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      child: Text(cancelText),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Confirm Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back(); // Close the dialog
                        if (onConfirm != null) onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: confirmColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: Icon(icon, size: 18,color: Colors.white,),
                      label: Text(confirmText,style: const TextStyle(color: Colors.white,fontSize: 14,fontWeight: FontWeight.w500),),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// /////////////////////////////////////////////////////
void showAddBranchDialog() {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final BranchController controller = Get.put(BranchController());
  const Color navyBlue = Color(0xFF3F51B5); // Matching FAB color
  const Color red = Color(0xFFB00020);

  Get.defaultDialog(
    title: "Add New Branch",
    titleStyle: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: navyBlue,
    ),
    radius: 10,
    backgroundColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
    content: Column(
      children: [
        const Icon(Icons.account_tree_rounded, size: 45, color: red),
        const SizedBox(height: 16),

        TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: "Branch Name",
            prefixIcon: const Icon(Icons.business_outlined, color: navyBlue),
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: locationController,
          decoration: InputDecoration(
            labelText: "Location",
            prefixIcon: const Icon(Icons.location_on_outlined, color: navyBlue),
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    ),

    actions: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// Cancel Button
          OutlinedButton.icon(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.close, color: red),
            label: const Text("Cancel", style: TextStyle(color: red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: red, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),

          /// Add Button
          ElevatedButton.icon(
            icon: const Icon(Icons.check, color: Colors.white),
            label: const Text("Add", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: navyBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 7),
            ),
            onPressed: () {
              final name = nameController.text.trim();
              final location = locationController.text.trim();

              if (name.isEmpty || location.isEmpty) {
                AppSnackbar.show(
                  title: "Error",
                  message: "Please fill all fields.",
                  type: SnackbarType.error,
                );
                return;
              }

              // Get.back(); // Close dialog
              controller.addBranch(name, location);
            },
          ),
        ],
      ),
    ],
  );
}

/// ********************************************** show branch list



void showAssignBranchDialog(String adminId) {
  final BranchController controller = Get.find<BranchController>();
  controller.clearSelectedBranches();
  controller.getAvailableBranchesList();

  Get.bottomSheet(
    Obx(() {
      if (controller.isLoading.value) {
        return Container(
          height: 150,
          color: Colors.white,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent),
          ),
        );
      }

      if (controller.getAvailableBranches.isEmpty) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Stack(
            children: [
              // ❌ Close Icon (Top Right)
              Positioned(
                right: 0,
                child:  InkWell(
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.close, color: Colors.red, size: 24),
                  ),
                ),
              ),

              // ✅ Center Empty Text
              Center(
                child: Text(
                  "No branches available.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),
            ],
          ),
        );
      }


      return DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔘 Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                // 🏷️ Title Row with Close Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.storefront, color: Colors.blue.shade900, size: 26),
                        const SizedBox(width: 8),
                        Text(
                          "Assign Branches",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => Get.back(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(Icons.close, color: Colors.red, size: 24),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // 🔍 Search Box
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.blueAccent, width: 1.3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search Branch...',
                      prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    onChanged: controller.filterBranch,
                  ),
                ),

                const SizedBox(height: 12),

                // 🏬 Branch List
                Expanded(
                  child: Obx(() {
                    final branches = controller.getFilteredBranches;

                    if (branches.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.only(top: 20),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            "No matching branches found.",
                            style: TextStyle(
                              color: Colors.red.shade400,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: scrollController,
                      itemCount: branches.length,
                      itemBuilder: (context, index) {
                        final branch = branches[index];
                        return Obx(() => Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 1.5,
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          child: CheckboxListTile(
                            title: Text(
                              branch.branchName,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              "📍 ${branch.location}",
                              style: const TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                            value: controller.selectedBranchIds.contains(branch.id),
                            onChanged: (_) => controller.toggleBranch(branch.id),
                            controlAffinity: ListTileControlAffinity.leading,
                            secondary: const Icon(Icons.store_mall_directory, color: Colors.redAccent),
                          ),
                        ));
                      },
                    );
                  }),
                ),

                const SizedBox(height: 12),

                // ✅ Assign Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (controller.selectedBranchIds.isNotEmpty) {
                        controller.assignBranchToAdmin(adminId);
                      } else {
                        AppSnackbar.show(
                          title: "No Branch Selected",
                          message: "Please select at least one branch.",
                          type: SnackbarType.info,
                        );
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: const Text(
                      "Assign Branches To Admin",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      elevation: 3,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }),
    isScrollControlled: true,
  );
}


/// ********************************************************* save and add belt


void showAddOrEditBeltDialog({Belt? belt}) {
  final controller = Get.put(BeltController());
  final TextEditingController nameController = TextEditingController(text: belt?.beltName ?? '');
  final TextEditingController levelController = TextEditingController(text: belt != null ? belt.beltLevel.toString() : '');
  final TextEditingController feeController = TextEditingController(text: belt?.fee ?? '');
  String? selectedColorName = belt != null
      ? colorOptions.entries.firstWhere(
        (entry) => entry.value == belt.color,
    orElse: () => const MapEntry('Red', Colors.red),
  ).key
      : null;

  RxString nameError = ''.obs;
  RxString levelError = ''.obs;
  RxString feeError = ''.obs;
  RxString colorError = ''.obs;

  Get.bottomSheet(
    Obx(() {
      return SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Colors.deepPurple, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      belt == null ? "🎖️ Add New Belt" : "✏️ Edit Belt",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.close, color: Colors.red, size: 26),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Name
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Belt Name",
                prefixIcon: const Icon(Icons.text_fields, color: Colors.deepPurple),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                errorText: nameError.value.isEmpty ? null : nameError.value,
              ),
            ),
            const SizedBox(height: 15),

            // Level
            TextField(
              controller: levelController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Belt Level",
                prefixIcon: const Icon(Icons.filter_9_plus, color: Colors.deepPurple),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                errorText: levelError.value.isEmpty ? null : levelError.value,
              ),
            ),

            const SizedBox(height: 15),

            // Fee
            TextField(
              controller: feeController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Fee Amount",
                prefixIcon: const Icon(Icons.attach_money, color: Colors.red),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                errorText: feeError.value.isEmpty ? null : feeError.value,
              ),
            ),

            const SizedBox(height: 15),

            // Color Dropdown
            DropdownButtonFormField<String>(
              value: selectedColorName,
              decoration: InputDecoration(
                labelText: "Select Belt Color",
                prefixIcon: const Icon(Icons.color_lens, color: Colors.blue),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                errorText: colorError.value.isEmpty ? null : colorError.value,
              ),
              items: colorOptions.keys.map((colorName) {
                return DropdownMenuItem(
                  value: colorName,
                  child: Row(
                    children: [
                      CircleAvatar(radius: 8, backgroundColor: colorOptions[colorName]),
                      const SizedBox(width: 10),
                      Text(colorName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                selectedColorName = value;
                colorError.value = '';
              },
            ),
            const SizedBox(height: 20),

            controller.isLoading.value
                ? const CircularProgressIndicator(color: Colors.green)
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
                ),
                icon: const Icon(Icons.save, color: Colors.white),
                label: Text(belt == null ? "Save Belt" : "Update Belt", style: TextStyle(color: Colors.white)),
                onPressed: () async {
                  // Clear Errors
                  nameError.value = '';
                  levelError.value = '';
                  feeError.value = '';
                  colorError.value = '';

                  bool hasError = false;

                  if (nameController.text.isEmpty) {
                    nameError.value = "⚠️ Enter Belt Name";
                    hasError = true;
                  }
                  if (levelController.text.isEmpty) {
                    levelError.value = "⚠️ Enter Belt Level";
                    hasError = true;
                  }
                  if (feeController.text.isEmpty) {
                    feeError.value = "⚠️ Enter Fee Amount";
                    hasError = true;
                  }
                  if (selectedColorName == null) {
                    colorError.value = "⚠️ Select a Color";
                    hasError = true;
                  }

                  if (hasError) return;

                  try {
                    bool success = await controller.saveBelt(
                      beltId: belt != null ? belt.id.toString() : "",
                      beltName: nameController.text.trim(),
                      beltLevel: int.parse(levelController.text.trim()),
                      fee: double.parse(feeController.text.trim()),
                      colorName: selectedColorName!,
                    );

                    if (success) {
                      Get.back(); // ✅ Close the dialog after success
                    }
                  } catch (e) {
                    AppSnackbar.show(
                      title: "❌ Error",
                      message: "Something went wrong: $e",
                      type: SnackbarType.error,
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      );
    }),
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
  );
}

/// ****************************************************************


void showAddOrEditTopicDialog({SyllabusTopic? topic}) {
  final controller = Get.put(TopicController());
  final TextEditingController nameController =
  TextEditingController(text: topic?.topicName ?? '');
  RxInt isCommon = (topic?.isCommon ?? 0).obs;

  RxString nameError = ''.obs;
  RxString commonError = ''.obs;

  Get.bottomSheet(
    Obx(() {
      return SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ===== Heading Row =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      topic == null ? Icons.add_circle_outline : Icons.edit,
                      color: Colors.deepPurple,
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      topic == null ? "📝 Add New Topic" : "✏️ Edit Topic",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.close, color: Colors.red, size: 26),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ===== Topic Name =====
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Topic Name",
                prefixIcon: const Icon(Icons.text_fields, color: Colors.deepPurple),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                errorText: nameError.value.isEmpty ? null : nameError.value,
              ),
            ),

            const SizedBox(height: 15),

            // ===== Is Common Dropdown =====
            DropdownButtonFormField<int>(
              value: isCommon.value,
              decoration: InputDecoration(
                labelText: "Is Common Topic?",
                prefixIcon: const Icon(Icons.star, color: Colors.orange),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                errorText: commonError.value.isEmpty ? null : commonError.value,
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text("✅ Yes (Common)")),
                DropdownMenuItem(value: 0, child: Text("❌ No (Not Common)")),
              ],
              onChanged: (value) {
                isCommon.value = value!;
                commonError.value = '';
              },
            ),

            const SizedBox(height: 20),

            // ===== Save Button =====
            controller.isLoading.value
                ? const CircularProgressIndicator(color: Colors.green)
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
                ),
                icon: const Icon(Icons.save, color: Colors.white),
                label: Text(
                  topic == null ? "Save Topic" : "Update Topic",
                  style: const TextStyle(color: Colors.white),
                ),

                onPressed: () async {
                  // Clear Errors
                  nameError.value = '';
                  commonError.value = '';

                  bool hasError = false;

                  if (nameController.text.isEmpty) {
                    nameError.value = "⚠️ Enter Topic Name";
                    hasError = true;
                  }
                  if (isCommon.value != 0 && isCommon.value != 1) {
                    commonError.value = "⚠️ Select Topic Type";
                    hasError = true;
                  }

                  if (hasError) return;

                  try {
                    bool success = await controller.saveTopic(
                      topicId: topic != null ? topic.id.toString() : "",
                      topicName: nameController.text.trim(),
                      isCommon: isCommon.value,
                    );

                    if (success) {
                      Get.back(); // ✅ Close the dialog after success
                    }
                    /// Clear TextField after save
                    nameController.clear();
                    isCommon.value = 0;
                  } catch (e) {
                    AppSnackbar.show(
                      title: "❌ Error",
                      message: "Something went wrong: $e",
                      type: SnackbarType.error,
                    );
                  }
                },

              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      );
    }),
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
  );
}


/// ***************************************************** assign belt to topic *********************************************


void showAssignTopicsBottomSheet(String beltId) {
  final TopicController controller = Get.put(TopicController());
  controller.clearSelectedTopics();
  controller.getAvailableTopicsList(beltId: beltId);

  Get.bottomSheet(
    Obx(() {
      if (controller.isLoading.value) {
        return Container(
          height: 200,
          color: Colors.white,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent),
          ),
        );
      }


      if (controller.availableTopics.isEmpty) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Stack(
            children: [
              // ❌ Close Icon (Top Right)
              Positioned(
                right: 0,
                child:  InkWell(
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.close, color: Colors.red, size: 24),
                  ),
                ),
              ),

              // ✅ Center Empty Text
              Center(
                child: Text(
                  "No available topics to assign.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),
            ],
          ),
        );
      }


      return DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ✅ Top Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                // ✅ Title
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment, color: Colors.blue.shade900),
                        const SizedBox(width: 8),
                        Text(
                          "Assign Topics to Belt",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ]),

                     InkWell(
                       onTap: () => Get.back(),
                       child: Container(
                         decoration: BoxDecoration(
                           color: Colors.red.withOpacity(0.1),
                           shape: BoxShape.circle,
                         ),
                         padding: const EdgeInsets.all(8),
                         child: const Icon(Icons.close, color: Colors.red, size: 26),
                       ),
                     ),

                   ],
                 ),
                const SizedBox(height: 12),


                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blueAccent, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search Topic...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: InputBorder.none,
                    ),
                    onChanged: (value) {
                      controller.filterTopic(value);
                    },
                  ),
                ),



                const SizedBox(height: 12),

                // ✅ Topics List
                Expanded(
                  child: Obx(() {
                    final topicList = controller.filteredTopics;

                    if (topicList.isEmpty) {
                      return Center(
                        child: Text(
                          "❌ No matching topics found.",
                          style: TextStyle(
                            color: Colors.red.shade400,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      controller: scrollController,
                      itemCount: topicList.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final topic = topicList[index];
                        return Obx(() => CheckboxListTile(
                          title: Text(
                            topic.topicName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            topic.isCommon == 1 ? "🌐 Common Topic" : "🔒 Private Topic",
                            style: TextStyle(
                              fontSize: 13,
                              color: topic.isCommon == 1
                                  ? Colors.deepPurple
                                  : Colors.teal,
                            ),
                          ),
                          value: controller.selectedTopicIds
                              .contains(topic.id.toString()),
                          onChanged: (_) =>
                              controller.toggleTopic(topic.id.toString()),
                          activeColor: Colors.red,
                          controlAffinity: ListTileControlAffinity.leading,
                          secondary: const Icon(Icons.book_outlined,
                              color: Colors.red),
                        ));
                      },
                    );
                  }),
                ),

                const SizedBox(height: 12),

                // ✅ Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (controller.selectedTopicIds.isNotEmpty) {
                        controller.assignTopicsToBelt(beltId);
                      } else {
                        AppSnackbar.show(
                          title: "No Topic Selected",
                          message: "Please select at least one topic.",
                          type: SnackbarType.info,
                        );
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline,
                        color: Colors.white),
                    label: const Text(
                      "Assign Topics",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }),
    isScrollControlled: true,
  );
}



/// ************************************************************* fee Structure

void showAddOrEditFeeStructureDialog({FeeStructure? fee}) {
  final controller = Get.put(FeeController());
  final branchController = Get.put(AdminBranchController());

  final TextEditingController durationController = TextEditingController(text: fee?.duration ?? '');
  final TextEditingController amountController = TextEditingController(text: fee?.amount.toString() ?? '');
  final TextEditingController discountController = TextEditingController(text: fee?.discount.toString() ?? '');

  RxString durationError = ''.obs;
  RxString amountError = ''.obs;
  RxString discountError = ''.obs;
  RxInt selectedBranchId = (fee?.branchId ?? 0).obs;


  Get.bottomSheet(
    Obx(() => SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(Get.context!).viewInsets.bottom + 20,
        left: 16,
        right: 16,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ======= Header =======
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    fee == null ? Icons.add : Icons.edit,
                    size: 26,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    fee == null ? "➕ Add Fee Structure" : "✏️ Edit Fee Structure",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),

              InkWell(
                onTap: () => Get.back(),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.close, color: Colors.red, size: 26),
                ),
              ),
            ],
          ),


          const SizedBox(height: 20),

          // ======= Branch Dropdown =======
          branchController.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : DropdownButtonFormField<int>(
            isExpanded: true,
            value: selectedBranchId.value != 0 ? selectedBranchId.value : null,
            items: branchController.branches.map((branch) {
              return DropdownMenuItem(
                value: branch.id,
                child: Text(branch.branchName,style:TextStyle(fontWeight: FontWeight.w600,color: Colors.grey[900],fontSize: 15),),
              );
            }).toList(),
            decoration: InputDecoration(
              labelText: "Select Branch",
              labelStyle: TextStyle(fontWeight: FontWeight.w600,color: Colors.grey[700],fontSize: 15),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (value) {
              if (value != null) selectedBranchId.value = value;
            },
          ),

          const SizedBox(height: 16),

          // ======= Duration =======
          TextField(
            controller: durationController,
            decoration: InputDecoration(
              labelText: "Duration (e.g., 3-Month)",
              prefixIcon: const Icon(Icons.calendar_today, color: Colors.indigo),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: durationError.value.isEmpty ? null : durationError.value,
            ),
          ),
          const SizedBox(height: 16),

          // ======= Amount =======
          TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Amount (₹)",
              prefixIcon: const Icon(Icons.currency_rupee, color: Colors.green),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: amountError.value.isEmpty ? null : amountError.value,
            ),
          ),
          const SizedBox(height: 16),

          // ======= Discount =======
          TextField(
            controller: discountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Discount (₹)",
              prefixIcon: const Icon(Icons.percent, color: Colors.orange),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: discountError.value.isEmpty ? null : discountError.value,
            ),
          ),
          const SizedBox(height: 24),

          // ======= Submit Button =======
          controller.isLoading.value
              ? const CircularProgressIndicator()
              : SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.save,color: Colors.white,),
              label: Text(fee == null ? "Save Fee Structure" : "Update Fee Structure",style: const TextStyle(color: Colors.white),),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                // Clear errors
                durationError.value = '';
                amountError.value = '';
                discountError.value = '';

                // Validate
                bool hasError = false;
                if (durationController.text.trim().isEmpty) {
                  durationError.value = "⚠️ Duration is required";
                  hasError = true;
                }
                if (amountController.text.trim().isEmpty) {
                  amountError.value = "⚠️ Amount is required";
                  hasError = true;
                }
                if (discountController.text.trim().isEmpty) {
                  discountError.value = "⚠️ Discount is required";
                  hasError = true;
                }
                if (selectedBranchId.value == 0) {
                  AppSnackbar.show(
                    title: "⚠️ Branch Required",
                    message: "Please select a branch",
                    type: SnackbarType.info,
                  );
                  hasError = true;
                }

                if (hasError) return;

                try {
                  final success = await controller.saveFeeStructure(
                    id: fee?.id.toString() ?? "NA",
                    branchId: selectedBranchId.value,
                    duration: durationController.text.trim(),
                    amount: int.tryParse(amountController.text.trim()) ?? 0,
                    discount: int.tryParse(discountController.text.trim()) ?? 0,
                  );

                  if (success) {
                    Get.back();
                    AppSnackbar.show(
                      title: "✅ Success",
                      message: fee == null ? "Fee structure added" : "Fee structure updated",
                      type: SnackbarType.success,
                    );
                  }
                } catch (e) {
                  AppSnackbar.show(
                    title: "❌ Error",
                    message: "Something went wrong: $e",
                    type: SnackbarType.error,
                  );
                }
              },
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    )),
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
  );
}

/// *************************************************************** fee pay


void showPayFeeModal({
  required BuildContext context,
  required String studentId,
  required String branchId,
}) {
  final controller = Get.put(FeeController());
  controller.fetchFeeStructures(branchId);

  Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.payments_rounded, color: Colors.blue.shade900, size: 28),
                    const SizedBox(width: 10),
                    Text("Pay Fee",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900)
                    ),
                  ],
                ),

                InkWell(
                  onTap: () => Get.back(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.close, color: Colors.red, size: 26),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "Select Fee Structure",
                labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade900),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              value: controller.selectedFeeStructureId.value,
              items: controller.feeStructures.map((fee) {
                return DropdownMenuItem<String>(
                  value: fee.id.toString(),
                  child: Text("${fee.duration} - ₹${fee.amount}",
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                );
              }).toList(),
              onChanged: (value) {
                controller.selectedFeeStructureId.value = value!;
              },
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "Payment Mode",
                labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade800),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              items: ['Cash', 'Online'].map((mode) {
                return DropdownMenuItem<String>(
                  value: mode,
                  child: Text(mode, style: const TextStyle(fontWeight: FontWeight.w500)),
                );
              }).toList(),
              onChanged: (value) {
                controller.paymentMode.value = value!;
              },
            ),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: () {
                controller.payFee(studentId: studentId, branchId: branchId);
              },
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: const Text("Submit Payment", style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade900,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 3,
              ),
            ),
          ],
        )),
      ),
    ),
  );
}


/// *****************************************************************************