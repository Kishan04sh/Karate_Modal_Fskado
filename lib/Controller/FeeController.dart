import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../Modal/FeeModal.dart';
import '../Modal/feeReciptModal.dart';
import '../Utility/Api.dart';
import '../Utility/AppSnackbar.dart';
import '../Utility/LoaderUtils.dart';
import '../Widget/billScreen.dart';


class FeeController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<FeeStructure> feeStructures = <FeeStructure>[].obs;
  RxList<FeeReceipt> adminTransactions = <FeeReceipt>[].obs;
  var selectedFeeStructureId = RxnString();
  var paymentMode = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFeeStructuresByAdmin();
  }

  Future<void> fetchFeeStructuresByAdmin() async {
    isLoading.value = true;
    try {
      final result = await Api.getFeeStructureByAdmin();
      feeStructures.value = result;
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

  /// *********************************************** admin fee pay transaction list

  Future<void> fetchAdminTransactions() async {
    isLoading.value = true;
    try {
      final List<FeeReceipt> result = await Api.getAdminTransaction(); // ✅ Your method
      adminTransactions.value = result;
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    }finally {
      isLoading.value = false;
    }
  }

  /// ******************************************88  fee structure by branch id

  Future<void> fetchFeeStructures(String branchId) async {
    try {
      final structures = await Api.getFeeStructureByBranchID(branchId);
      feeStructures.value = structures;
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    }
  }


/// ********************************************** pay fee

  Future<void> payFee({
    required String studentId,
    required String branchId,
  }) async {
    if (selectedFeeStructureId.value == null || paymentMode.value.isEmpty) {
      AppSnackbar.show(
        title: "Validation",
        message: "Please select fee structure and payment mode.",
        type: SnackbarType.error,
      );
      return;
    }

    try {
      final response = await Api.payFeeStudent(
        studentId: studentId,
        branchId: branchId,
        feeStructureId: selectedFeeStructureId.value!,
        paymentMode: paymentMode.value,
      );

      if (response['success'] == true) {
        final data = response['data'];
        final receipt = FeeReceipt.fromJson(data);
        Get.back(); // Close dialog
        Get.dialog(SuccessAnimationDialog(onComplete: () {
          //Get.to(() => BillScreen(receipt: receipt));
          Get.off(() => BillScreen(receipt: receipt));
        }));
      }
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    }
  }

  /// ******************************************88 save fee and edit structure

  Future<bool> saveFeeStructure({
    required String id,
    required int branchId,
    required String duration,
    required int amount,
    required int discount,
  }) async {
    isLoading.value = true;

    final adminId = Api.getAdminId(); // ✅ Replace with your actual logic
    print("Saving fee structure... $adminId");

    try {
      final response = await http.post(
        Uri.parse('${Api.baseUrl}/fee_structure/save'),
        body: {
          'id': id.toString(),
          'branch_id': branchId.toString(),
          'duration': duration,
          'amount': amount.toString(),
          'discount': discount.toString(),
          'admin_id': adminId ?? "NA",
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        await fetchFeeStructuresByAdmin(); // Refresh list after save
        return true;
      } else {
        AppSnackbar.show(
          title: "❌ Error",
          message: data['message'] ?? "Something went wrong",
          type: SnackbarType.error,
        );
        return false;
      }
    } catch (e) {
      print("Error saving fee: $e");
      AppSnackbar.show(
        title: "❌ Error",
        message: "Network or server error: $e",
        type: SnackbarType.error,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

/// *******************************************8 deleted fee structure

  void deleteFeeStructure(int feeId) async {
    try {
      final res = await Api.deleteFeeStructure(feeId);
      final message = res['message'].toString();

      if (res['success'] == true) {
        AppSnackbar.show(
          title: "✅ Success",
          message: "Fee structure deleted successfully.",
          type: SnackbarType.success,
        );
        // ✅ Call the function to refresh UI
        await fetchFeeStructuresByAdmin();
      } else {
        AppSnackbar.show(
          title: "❌ Error",
          message: message,
          type: SnackbarType.error,
        );
      }
    } catch (e) {
      AppSnackbar.show(
        title: "❌ Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    }
  }


/// *******************************************************************************


}
