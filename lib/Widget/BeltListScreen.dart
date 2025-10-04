import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/BeltController.dart';
import '../Utility/DialogHelper.dart';
import '../Utility/ShimmerWidget.dart';
import '../Widget/syllabuShowScreen.dart';

class BeltListScreen extends StatefulWidget {
  const BeltListScreen({super.key});

  @override
  State<BeltListScreen> createState() => _BeltListScreenState();
}

class _BeltListScreenState extends State<BeltListScreen> {
  final BeltController controller = Get.put(BeltController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Belt List Screen",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 19),
        ),
        backgroundColor: Colors.blue[900],
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const ShimmerWidget();
        } else if (controller.beltList.isEmpty) {
          return Center(
            child: Text(
              'No belts available.',
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800], fontSize: 16),
            ),
          );
        } else {
          return ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: controller.beltList.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final belt = controller.beltList[index];
              final textColor = belt.color.computeLuminance() > 0.5 ? Colors.black : Colors.white;

              return Material(
                shadowColor: Colors.black26,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: belt.color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: ClipOval(
                        child: Image.asset(
                          "assets/img/2.jpg",
                          width: 35,
                          height: 35,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    title: Text(
                      "${belt.beltLevel}TH ${belt.beltName}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    subtitle: Text(
                      'Exam Fee: ₹${belt.fee}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: textColor.withOpacity(0.8),
                      ),
                    ),


                    trailing: controller.isSuperAdmin.value
                        ? PopupMenuButton<String>(
                      color: Colors.white,
                      onSelected: (value) {
                        if (value == 'delete') {
                          DialogHelper.showConfirmationDialog(
                            title: "Delete ${belt.beltName}?",
                            message: "Are you sure you want to delete this belt? This action cannot be undone.",
                            confirmText: "Delete",
                            cancelText: "Cancel",
                            confirmColor: Colors.red,
                            icon: Icons.delete_forever,
                            iconBgColor: const Color(0xFFFFEAEA),
                            onConfirm: () {
                              controller.deleteBelt(belt.id.toString());
                            },
                          );
                        } else if (value == 'edit') {
                          showAddOrEditBeltDialog(belt: belt);
                        }
                        else if (value == 'Map') {
                          showAssignTopicsBottomSheet(belt.id.toString());
                        }
                      },
                      itemBuilder: (context) => [

                        const PopupMenuItem(
                          value: 'Map',
                          child: Row(
                            children: [
                              Icon(Icons.map, color: Colors.orange),
                              SizedBox(width: 8),
                              Text("Map To Belt"),
                            ],
                          ),
                        ),

                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, color: Colors.green),
                              SizedBox(width: 8),
                              Text("Edit Belt"),
                            ],
                          ),
                        ),

                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.red),
                              SizedBox(width: 8),
                              Text("Delete Belt"),
                            ],
                          ),
                        ),
                      ],
                      icon: Icon(Icons.more_vert, color: textColor),
                    )
                        :
                    Icon(Icons.chevron_right, color: textColor, size: 39,),



                    onTap: () {
                      Get.to(() => SyllabusShowScreen(beltId: belt.id, colorId: belt.color));
                    },
                  ),

                ),
              );
            },
          );
        }
      }),
    );
  }
}
