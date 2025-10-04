import 'package:get/get.dart';
import '../Modal/SyllabusModel.dart';
import '../Utility/Api.dart';
import '../Utility/AppSnackbar.dart';

class TopicController extends GetxController {
  RxList<SyllabusTopic> topicList = <SyllabusTopic>[].obs;
  RxList<SyllabusTopic> topicFilterList = <SyllabusTopic>[].obs;
  RxBool isLoading = false.obs;

  /// For Assign Topics to Belt
  RxList<SyllabusTopic> availableTopics = <SyllabusTopic>[].obs;
  RxList<SyllabusTopic> filteredTopics = <SyllabusTopic>[].obs;
  RxList<String> selectedTopicIds = <String>[].obs;

  /// ✅ Fetch all topics from API
  Future<void> fetchAllTopics() async {
    isLoading.value = true;
    try {
      final topics = await Api.fetchAllTopic();
      topicList.value = topics;
      topicFilterList.assignAll(topics);
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ✅ Search topics locally
  void searchTopic(String query) {
    if (query.isEmpty) {
      topicFilterList.assignAll(topicList);
    } else {
      final lowerQuery = query.toLowerCase();
      topicFilterList.assignAll(
        topicList.where((topic) => topic.topicName.toLowerCase().contains(lowerQuery)),
      );
    }
  }

  /// ✅ Delete Topic
  Future<void> deleteTopic(String topicId) async {
    try {
      final res = await Api.deleteTopic(topicId);  // API function for delete
      final message = res['message'].toString();

      if (res['success'] == true) {
        await fetchAllTopics();
        AppSnackbar.show(
          title: "Deleted",
          message: "Topic deleted successfully",
          type: SnackbarType.success,
        );
      } else {
        AppSnackbar.show(
          title: "Error",
          message: message,
          type: SnackbarType.error,
        );
      }
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    }
  }


  /// **************************************************************** topic save

  Future<bool> saveTopic({
    required String topicId,
    required dynamic isCommon,
    required String topicName,
  }) async {
    isLoading.value = true;
    try {
      final res = await Api.saveTopic(
        topicId,
        isCommon,
        topicName,
      );
      if (res['success'] == true) {
        Get.back(); // ✅ First close the dialog

        // ✅ Then show Snackbar with slight delay so dialog is fully closed
        Future.delayed(const Duration(milliseconds: 300), () {
          AppSnackbar.show(
            title: "✅ Success",
            message: res['message'] ?? "Topic saved successfully!",
            type: SnackbarType.success,
          );
        });
        fetchAllTopics();
        return true; // ✅ Success
      } else {
        AppSnackbar.show(
          title: "❌ Failed",
          message: res['message'] ?? "Failed to save Topic!",
          type: SnackbarType.error,
        );
        return false; // ❌ API failed
      }
    } catch (e) {
      AppSnackbar.show(
        title: "❌ Error",
        message: "Something went wrong: $e",
        type: SnackbarType.error,
      );
      return false; // ❌ Error
    } finally {
      isLoading.value = false;
    }
  }

  /// ********************************************************************


  /// -------------------------------------------------------------------------
  /// ✅ FETCH UNASSIGNED TOPICS FOR BELT
  /// ✅ Fetch Unassigned Topics for Belt
  Future<void> getAvailableTopicsList({required String beltId}) async {
    isLoading.value = true;
    try {
      final response = await Api.getUnAssignTopicList(beltId: beltId);
      if (response['success'] == true && response['data'] != null) {
        availableTopics.value = (response['data'] as List)
            .map((e) => SyllabusTopic.fromJson(e))
            .toList();
        filteredTopics.assignAll(availableTopics);
      } else {
        availableTopics.clear();
        filteredTopics.clear();
      }
    } catch (e) {
      print("Error fetching unassigned topics: $e");
      availableTopics.clear();
      filteredTopics.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// ✅ Filter Topics (Search Box)
  void filterTopic(String query) {
    if (query.isEmpty) {
      filteredTopics.assignAll(availableTopics);
    } else {
      final lowerQuery = query.toLowerCase();
      filteredTopics.assignAll(
        availableTopics.where((topic) => topic.topicName.toLowerCase().contains(lowerQuery)),
      );
    }
  }

  /// ✅ Select/Deselect Topic
  void toggleTopic(String topicId) {
    if (selectedTopicIds.contains(topicId)) {
      selectedTopicIds.remove(topicId);
    } else {
      selectedTopicIds.add(topicId);
    }
    selectedTopicIds.refresh();  // 🟢 Very Important for UI Update
  }


  /// ✅ Clear Selection
  void clearSelectedTopics() {
    selectedTopicIds.clear();
  }

  /// ✅ Map Selected Topics to Belt
  Future<void> assignTopicsToBelt(String beltId) async {
    isLoading.value = true;
    try {
      final response = await Api.mapTopicsToBelt(
        beltId: beltId,
        topicIds: selectedTopicIds.toList(),
      );

      if (response['success'] == true) {
        Get.back();
        AppSnackbar.show(
          title: "Success",
          message: response['message'] ?? "Topics assigned successfully!",
          type: SnackbarType.success,
        );

      } else {
        AppSnackbar.show(
          title: "Failed",
          message: response['message'] ?? "Failed to assign topics!",
          type: SnackbarType.error,
        );
      }
    } catch (e) {
      print("Error while assigning topics: $e");
      AppSnackbar.show(
        title: "Error",
        message: "Error while assigning topics.",
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ✅ Expose Filtered Topics to UI
  List<SyllabusTopic> get getFilteredTopics => filteredTopics;


}
