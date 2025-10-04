
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../Modal/BeltModal.dart';
import '../Modal/SyllabusModel.dart';
import '../Utility/Api.dart';
import '../Utility/AppSnackbar.dart';

class BeltController extends GetxController{
  var beltList = <Belt>[].obs;
  var syllabus = Rxn<SyllabusModel>();
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var isSuperAdmin = false.obs;   // ✅ 👈 Add this
  final box = GetStorage();

  @override
  void onInit() {
    fetchBelts();
    checkUserRole();
    super.onInit();
  }

  void checkUserRole() {
    final storedRole = box.read('isSuperAdmin')?.toString().toLowerCase() ?? 'no';
    isSuperAdmin.value = storedRole == 'yes';
    print("✅ User is Super Admin: ${isSuperAdmin.value}");
  }

  void fetchBelts() async {
    try {
      isLoading(true);
      var belts = await Api.fetchAllBelt();
      beltList.value = belts;
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading(false);
    }
  }

  /// ///////////////////////////////////////////////////

  Future<void> fetchSyllabus(int beltId) async {
    try {
      isLoading(true);
      errorMessage('');
      final result = await Api.fetchBeltSyllabus(beltId);
      syllabus.value = result;
    } catch (e) {
      errorMessage(e.toString());
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading(false);
    }
  }

/// ////////////////////////////////////////////////// save belt and edit


  Future<bool> saveBelt({
    required String beltId,
    required String beltName,
    required int beltLevel,
    required double fee,
    required String colorName,
  }) async {
    isLoading.value = true;
    try {
      final res = await Api.saveBelt(
        beltId,
        beltName,
        beltLevel,
        fee,
        colorName,
      );
      if (res['success'] == true) {
        Get.back(); // ✅ First close the dialog

        // ✅ Then show Snackbar with slight delay so dialog is fully closed
        Future.delayed(const Duration(milliseconds: 300), () {
          AppSnackbar.show(
            title: "✅ Success",
            message: res['message'] ?? "Belt saved successfully!",
            type: SnackbarType.success,
          );
        });
        fetchBelts();
        return true; // ✅ Success
      } else {
        AppSnackbar.show(
          title: "❌ Failed",
          message: res['message'] ?? "Failed to save belt!",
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

  /// ************************************************** delete belt

  void deleteBelt(String beltId) async {
    try {
      final res = await Api.deleteBelt(beltId);
      final message = res['message'].toString();
      if (res['success'] == true) {
        AppSnackbar.show(title: "Deleted", message: "Belt deleted Successfully", type: SnackbarType.success);
        fetchBelts();
      } else {
        AppSnackbar.show(title: "Error", message: message, type: SnackbarType.error);
        throw Exception(message);
      }
    } catch (e) {
      AppSnackbar.show(title: "Error", message: e.toString(), type: SnackbarType.error);
    }
  }


}