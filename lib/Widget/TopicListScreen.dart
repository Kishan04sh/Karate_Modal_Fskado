

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/TopicController.dart';
import '../Modal/SyllabusModel.dart';
import '../Utility/DialogHelper.dart';
import '../Utility/ShimmerWidget.dart';

class TopicListScreen extends StatefulWidget {
  const TopicListScreen({super.key});

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final TopicController controller = Get.put(TopicController());

  @override
  void initState() {
    super.initState();
    controller.fetchAllTopics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "📚 Syllabus Topics",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.blue[900],
        elevation: 3,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const ShimmerWidget();
        } else if (controller.topicList.isEmpty) {
          return Center(
            child: Text(
              "No topics found 😕",
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800], fontSize: 16),
            ),
          );
        } else {
          return Column(
            children: [
              // Search Field
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "🔎 Search topics...",
                    prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide(color: Colors.deepPurple.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                    ),
                  ),
                  onChanged: controller.searchTopic,
                ),
              ),

              const SizedBox(height: 10),

              // List with Pull to Refresh
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => controller.fetchAllTopics(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    itemCount: controller.topicFilterList.length,
                    itemBuilder: (context, index) {
                      final SyllabusTopic topic = controller.topicFilterList[index];
                      final bool isCommon = topic.isCommon == 1;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          color: isCommon ? Colors.green[50] : Colors.orange[50], // ✅ Background
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCommon ? Colors.green[200]! : Colors.orange[200]!,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          leading: CircleAvatar(
                            radius: 24,
                            backgroundColor: isCommon ? Colors.green[100] : Colors.orange[100],
                            child: Text(
                              "${index + 1}",
                              style: TextStyle(
                                color: isCommon ? Colors.green[800] : Colors.orange[800],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            topic.topicName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),

                          // ✅ Subtitle Badge (Fixed Height, No Expansion, One Line Only)
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: topic.isCommon == 1 ? Colors.green[600] : Colors.orange[600],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  topic.isCommon == 1 ? "✅ Common Topic" : "⭐ Not Common",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),


                          trailing: PopupMenuButton<String>(
                            color: Colors.white,
                            onSelected: (value) {
                              if (value == 'delete') {
                                DialogHelper.showConfirmationDialog(
                                  title: "Delete Topic?",
                                  message: "Are you sure you want to delete '${topic.topicName}'?",
                                  confirmText: "Delete",
                                  cancelText: "Cancel",
                                  confirmColor: Colors.red,
                                  icon: Icons.delete_forever,
                                  iconBgColor: const Color(0xFFFFEAEA),
                                  onConfirm: () {
                                    controller.deleteTopic(topic.id.toString());
                                  },
                                );
                              } else if (value == 'edit') {
                                showAddOrEditTopicDialog(topic: topic);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, color: Colors.green),
                                    SizedBox(width: 8),
                                    Text("Edit Topic"),
                                  ],
                                ),
                              ),

                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text("Delete Topic"),
                                  ],
                                ),
                              ),
                            ],
                            icon: Icon(Icons.more_vert, color: Colors.grey[800]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 50,)
            ],
          );
        }
      }),


      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddOrEditTopicDialog(),
        icon: const Icon(
          Icons.playlist_add,
          size: 24,
          color: Colors.white,
        ),
        label: const Text(
          "Add Topic",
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
}
