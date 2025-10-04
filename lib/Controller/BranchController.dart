import 'package:get/get.dart';
import 'package:karatemodal/Utility/Api.dart';
import '../Modal/BranchModal.dart';
import '../Utility/AppSnackbar.dart';

class BranchController extends GetxController{
  var branches = <Branch>[].obs;
  var getAvailableBranches =<Branch>[].obs;
  var isLoading = true.obs;
  var filteredBranches = <Branch>[].obs;
  var getFilteredBranches = <Branch>[].obs;
  var selectedBranchIds = <int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllBranches();
    getAvailableBranchesList();
  }

  /// **************************************************

  void fetchAllBranches() async {
    try {
      isLoading.value = true;
      final result = await Api.branchAllList();
      branches.value = result.data;
      filteredBranches.value = result.data;
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );    } finally {
      isLoading.value = false;
    }
  }

/// **************************************************
  void getAvailableBranchesList() async {
    try {
      isLoading.value = true;
      final result = await Api.getAvailableBranches();
      getAvailableBranches.value = result.data;
      getFilteredBranches.value = result.data;
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );    } finally {
      isLoading.value = false;
    }
  }






  ///???????????????????????????????????????????????//
  /// ✅ Delete deleteBranch
  void deleteBranch(String branchId) async {
    try {
      final res = await Api.deleteBranch(branchId);
      final message = res['message'].toString();

      if (res['success'] == true) {
        fetchAllBranches(); // Refresh after deletion
        AppSnackbar.show(title: "Deleted", message: "Branch deleted Successfully", type: SnackbarType.success);
      } else {
        AppSnackbar.show(title: "Error", message: message , type: SnackbarType.error);
        throw Exception(message);
      }
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }
/// *************************************************************

  void addBranch(String name, String location) async {
    try {
      final res = await Api.addBranch(name: name, location: location);
      final message = res['message'].toString();

      if (res['success'] == true) {
        fetchAllBranches();
        Get.back();
        AppSnackbar.show(title: "Success", message: message , type: SnackbarType.success);
      } else {
        AppSnackbar.show(title: "Error", message: message , type: SnackbarType.error);
      }
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }


  /// ********************************************************
  void filterBranch(String query) {
    if (query.trim().isEmpty) {
      filteredBranches.value = branches;
      getFilteredBranches.value = getAvailableBranches;
    } else {
      filteredBranches.value = branches.where((branch) {
        final name = branch.branchName.toLowerCase();
        final location = branch.location.toLowerCase();
        final input = query.toLowerCase();
        return name.contains(input) || location.contains(input);
      }).toList();

      getFilteredBranches.value = getAvailableBranches.where((branch) {
        final name = branch.branchName.toLowerCase();
        final location = branch.location.toLowerCase();
        final input = query.toLowerCase();
        return name.contains(input) || location.contains(input);
      }).toList();

    }
  }

  /// ******************************************************
  // 🔹 Toggle branch selection
  void toggleBranch(int branchId) {
    if (selectedBranchIds.contains(branchId)) {
      selectedBranchIds.remove(branchId);
    } else {
      selectedBranchIds.add(branchId);
    }
  }

  void clearSelectedBranches() {
    selectedBranchIds.clear();
  }

  /// 🔹 Assign branches to admin //////////////////////////////////////////////////////
  Future<void> assignBranchToAdmin(String adminId) async {
    try {
      final branchIds = selectedBranchIds.join(',');
      final response = await Api.assignBranchToAdmin(adminId, branchIds);
      final message = response['message'].toString();

      if (response['success'] == true) {
        AppSnackbar.show(title: "Success", message: message, type: SnackbarType.success);
        clearSelectedBranches(); // optional
        getAvailableBranchesList();
      } else {
        print("message $message");
        AppSnackbar.show(title: "Failed", message: message , type: SnackbarType.error);
      }
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }




}