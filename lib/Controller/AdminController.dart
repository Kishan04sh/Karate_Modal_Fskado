import 'package:get/get.dart';
import '../Modal/BranchModal.dart';
import '../Modal/pendingFeeModal.dart';
import '../Modal/studentModal.dart';
import '../Utility/Api.dart';
import '../Utility/AppSnackbar.dart';


class AdminBranchController extends GetxController {
  RxList<Branch> branches = <Branch>[].obs;
  RxList<PendingStudent> pendingStudents = <PendingStudent>[].obs;
  RxBool isLoading = false.obs;
  RxBool isStudentLoading = false.obs;
  var studentList = <Student>[].obs;
  final selectedBranchId = Rxn<String>();


  @override
  void onInit() {
    super.onInit();
    fetchAllAssignBranches();
  }

  void fetchAllAssignBranches() async {
    try {
      isLoading.value = true;
      final result = await Api.assignAdminsBranchList();
      branches.value = result;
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

/// ************************************************************** load pending list

  void loadPendingStudents(String branchId) async {
    try {
      isStudentLoading.value = true;
      final result = await Api().fetchFeePendingStudents(branchId);
      pendingStudents.value = result;
    } catch (e) {
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isStudentLoading.value = false;
    }
  }

  ///***************************************************************** student by branch id

  Future<void> fetchBranchIdToStudent(int branchId) async {
    isLoading.value = true;
    try{
      final jsonData = await Api.getStudentByBranchId(branchId);
      if (jsonData['success'] == true) {
        var students = jsonData['data'] as List;
        studentList.value = students.map((e) => Student.fromJson(e)).toList();
      } else {

        AppSnackbar.show(
          title: "API Error",
          message: "Failed to add student ${jsonData['message']}",
          type: SnackbarType.error,
        );
      }
    }catch(e){
      print("error $e");
      AppSnackbar.show(
        title: "Error",
        message: e.toString(),
        type: SnackbarType.error,
      );
    }finally {
      isLoading.value = false;
    }
  }
  /// ************************************************ update student stuats

  /// ✅ Toggle status (active <-> inactive)
  void toggleStatus(Student student) async {
    // Toggle status int value (1->0 or 0->1)
    final int newStatus = student.status == 1 ? 0 : 1;

    try {
      final res = await Api.updateStudentStatus(student.id, newStatus);
      final message = res['message'].toString();

      if (res['success'] == true) {
        fetchBranchIdToStudent(student.branchId); // ✅ Refresh Student List after status change
        AppSnackbar.show(
          title: "Success",
          message: "Student status updated successfully.",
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

  /// *************************888 student deleted

  void deleteStudent(int studentId, int branchId) async {
    try {
      final res = await Api.deleteStudent(studentId);
      final message = res['message'].toString();

      if (res['success'] == true) {
        AppSnackbar.show(
          title: "Success",
          message: "Student deleted successfully.",
          type: SnackbarType.success,
        );
        // ✅ Optionally refresh student list after delete
        fetchBranchIdToStudent(branchId);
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


/// **************************************************************************

}
