
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:karatemodal/Modal/BeltModal.dart';
import 'package:karatemodal/Modal/BranchModal.dart';
import 'package:karatemodal/Modal/FeeModal.dart';
import 'package:karatemodal/Modal/feeReciptModal.dart';
import '../Modal/AdminModal.dart';
import '../Modal/SyllabusModel.dart';
import '../Modal/pendingFeeModal.dart';
import '../Modal/studentModal.dart';

class Api {
  static const String baseUrl = "https://marcksitservices.com/my_Api/api";
  static const String imgUrl = "https://marcksitservices.com/my_Api/";
  static final GetStorage box = GetStorage();

  static String? getToken() => box.read('token');
  static String? getAdminId() => box.read('userId');

  static Map<String, String> getHeaders() {
    final token = getToken();
    print("token : $token");
    return {
      'Authorization': token ?? '',
      'Accept': 'application/json',
    };
  }

  /// ✅ Login API
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/admin/login"),
        body: {'email': email, 'password': password},
      );
      //print("response.body ${response.body}");
      return jsonDecode(response.body);
    } catch (e) {
      //print("Login failed: $e");
      throw Exception('Login failed: $e');
    }
  }

  /// ✅ Delete Admin
  static Future<Map<String, dynamic>> deleteAdmin(String adminId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/admin/delete"),
        headers: getHeaders(),
        body: {'admin_id': adminId},
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Delete admin error: $e");
    }
  }

  /// ✅ Change Admin Status
  static Future<Map<String, dynamic>> updateAdminStatus(String adminId, String status) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/admin/status"),
        headers: getHeaders(),
        body: {'admin_id': adminId, 'status': status},
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Status update failed: $e");
    }
  }

  /// ✅ Load Admin List ************************************************
  static Future<List<Admin>> loadAdminsList() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/list'),
        headers: getHeaders(),
      );
      // print("response.body ${response.body}");
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return (data['data'] as List).map((e) => Admin.fromJson(e)).toList();
      } else {
        print(data['message'] ?? 'Failed to fetch admin list');
        throw Exception(data['message'] ?? 'Failed to fetch admin list');
      }
    } catch (e) {
      print("Error loading admin list: $e");
      throw Exception("Error loading admin list: $e");
    }
  }

  /// ************************************************************* change password

  static Future<Map<String,dynamic>> changePassword(String oldPassword, String newPassword, String confirmPassword) async{
    try{

      final response = await http.post(Uri.parse('$baseUrl/admin/change_password'),
          headers: getHeaders(),
        body: {
          'old_password': oldPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        },
      );
      return jsonDecode(response.body);
    }catch (e){
      print("ChangePassword failed $e");
      throw Exception("ChangePassword failed $e");
    }
  }

 /// *********************************************************************

  Future<Map<String, dynamic>> addAdmin({
    required String name,
    required String email,
    required String password,
    required String mobile,
    required String gender,}) async {
    try{
      final response = await http.post(
        Uri.parse("$baseUrl/admin/create"),
        headers: getHeaders(),
        body: {
          'admin_name': name,
          'email': email,
          'password': password,
          'mobile_no': mobile,
          'gender': gender,
        },
      );
      return jsonDecode(response.body);
    } catch(e){
      throw Exception("Error loading admin create: $e");
    }
  }

  /// *************************************************************
/// ****************************************8 Branch Api **************************

  static Future<BranchResponse> branchAllList() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/branch/list'),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return BranchResponse.fromJson(data);
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch branch list');
      }
    } catch (e) {
      throw Exception("Error loading branch list: $e");
    }
  }


/// ********************************************************************************

  static Future<BranchResponse> getAvailableBranches() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/branch/getAvailableBranches'),
        headers: getHeaders(),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return BranchResponse.fromJson(data);
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch branch list');
      }
    } catch (e) {
      throw Exception("Error loading branch list: $e");
    }
  }

/// *************************** get assign branch by admin

  static Future<BranchResponse> getAssignByAdminBranches(String adminId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/branch/by_admin'),
        headers: getHeaders(),
        body: {
          'admin_id': adminId,
        },
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return BranchResponse.fromJson(data);
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch Assign ByAdmin Branches');
      }
    } catch (e) {
      throw Exception("Error loading Assign By Admin Branches: $e");
    }
  }

  ///****************************************************
  /// ✅ Delete Branch

  static Future<Map<String, dynamic>> deleteBranch(String branchId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/branch/delete"),
        headers: getHeaders(),
        body: {'branch_id': branchId},
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Delete branch error: $e");
    }
  }

/// *******************************************************

  static Future<Map<String, dynamic>> addBranch({
    required String name,
    String? location,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/branch/add"),
        headers: getHeaders(),
        body: {
          'branch_name': name,
          'location': location,
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Add branch error: $e");
    }
  }


  /// ********************************************8 assign admin to branch

  static Future<Map<String, dynamic>> assignBranchToAdmin(String adminId, String branchIds) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/branch/addBranchToadmin"),
        headers: getHeaders(),
        body: {
          'admin_id': adminId,
          'branch_ids': branchIds,
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      print("message eroor $e");
      throw Exception("Assign Branch Error: $e");
    }
  }




  /// ************************************ Belt Api *********************************************
///**********************************************************************************************

  static Future<List<Belt>> fetchAllBelt() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/belt/all"));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['success'] == true) {
          List<Belt> belts = (jsonData['data'] as List)
              .map((beltJson) => Belt.fromJson(beltJson))
              .toList();
          return belts;
        } else {
          throw Exception(jsonData['message']);
        }
      } else {
        throw Exception('Failed with status code: ${response.body}');
      }
    } catch (e) {
      print("API Error fetching belts: $e");
      throw Exception("belt Error: $e");
    }
  }


/// ********************************************************************************

  static Future<Map<String, dynamic>> saveBelt(
      String? beltId,
      String beltName,
      int beltLevel,
      dynamic fee,
      String color,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/belt/saveBelt'),
        headers: getHeaders(),
        body: {
          "id": beltId.toString(),
          "belt_name": beltName,
          "belt_level": beltLevel.toString(),
          "fee": fee.toString(),
          "color": color,
        },
      );

      final jsonData = jsonDecode(response.body);
      return jsonData;
    } catch (e) {
      print("API Error saving belt: $e");
      throw Exception("API Error: $e");
    }
  }



  /// **********************************************************************************


  static Future<Map<String, dynamic>> deleteBelt(String beltId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/belt/delete"),
        headers: getHeaders(),
        body: {'belt_id': beltId},
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Delete Belt error: $e");
    }
  }


  /// ***********************************************************************************

  static Future<SyllabusModel> fetchBeltSyllabus(int beltId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/belt/syllabus'),
        body: jsonEncode({"beltId": beltId}),
      );
      final jsonData = jsonDecode(response.body);
      if (jsonData['success'] == true) {
        return SyllabusModel.fromJson(jsonData['data']);
      } else {
        throw Exception(jsonData['message']);
      }
    } catch (e) {
      throw Exception("API Error: $e");
    }
  }

  /// ****************************************************************************** Topic

  static Future<List<SyllabusTopic>> fetchAllTopic() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/belt/allTopic"),
          headers: getHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['success'] == true) {
          List<SyllabusTopic> topics = (jsonData['data'] as List)
              .map((topicJson) => SyllabusTopic.fromJson(topicJson))
              .toList();
          return topics;
        } else {
          throw Exception(jsonData['message']);
        }
      } else {
        throw Exception('Failed with status code: ${response.body}');
      }
    } catch (e) {
      print("API Error fetching topics: $e");
      throw Exception("Topic Error: $e");
    }
  }

/// ************************************************************************** topic delete
  static Future<Map<String, dynamic>> deleteTopic(String topicId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/topic/delete"),
        headers: getHeaders(),
        body: {'TopicId': topicId},
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Delete Belt error: $e");
    }
  }

  /// ****************************************************************** save topic


  static Future<Map<String, dynamic>> saveTopic(
      String? topicId,
      dynamic isCommon,
      String topicName,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/topic/save'),
        headers: getHeaders(),
        body: {
          "id": topicId.toString(),
          "is_common": isCommon.toString(),
          "topic_name": topicName,
        },
      );

      final jsonData = jsonDecode(response.body);
      return jsonData;
    } catch (e) {
      print("API Error saving Topic: $e");
      throw Exception("API Error: $e");
    }
  }

  /// ************************************************

  static Future<Map<String, dynamic>> mapTopicsToBelt({
    required String beltId,
    required List<String> topicIds,
  }) async {
    try {
      final Map<String, String> body = {
        'belt_id': beltId,
        for (int i = 0; i < topicIds.length; i++) 'topic_ids[$i]': topicIds[i],
      };

      final response = await http.post(
        Uri.parse('$baseUrl/belt/mapTopics'),
        headers: getHeaders(), // Token ya Authorization header
        body: body,
      );

      final jsonData = jsonDecode(response.body);
      print("API Response: $jsonData");
      return jsonData;
    } catch (e) {
      print("API Error mapping topics: $e");
      throw Exception("API Error: $e");
    }
  }

/// ************************************************************* get assign topic list


  static Future<Map<String,dynamic>> getUnAssignTopicList({required String beltId}) async{
      try{
        final response = await http.post(
          Uri.parse('$baseUrl/belt/unassignedTopic'),
          headers: getHeaders(),
          body: {
            "belt_id":beltId,
          },
        );
        final jsonData = jsonDecode(response.body);
        print("API Response: $jsonData");
        return jsonData;
      }catch (e){
        print("API Error unassigned topics: $e");
        throw Exception("API Error: $e");
      }
  }

/// *************************************************************** admin branch list

  static Future<List<Branch>> assignAdminsBranchList() async {
    final adminId = getAdminId();
    print("admoinId : $adminId}");
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/branch/by_admin'),
        body: {
        "admin_id" : adminId ?? "NA",
        },
      );

      final data = jsonDecode(response.body);
      print("data: $data");
      if (response.statusCode == 200 && data['success'] == true) {
        return (data['data'] as List).map((e) => Branch.fromJson(e)).toList();
      } else {
        print("data['message']: ${data['message']}");
        throw Exception(data['message'] ?? 'Failed to fetch admin Branch list');
      }
    } catch (e) {
      throw Exception("Error loading admin Branch list: $e");
    }
  }

  /// *************************************************************** list of student by brench id

  static Future<Map<String, dynamic>> getStudentByBranchId(int branchId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/student/GetByBranchId'),
        body: {
          'branchId': branchId.toString(),  // ✅ Convert int to string
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return jsonData;
      } else {
        throw Exception('Failed to load students. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading Get student By Branch ID list: $e');
    }
  }


  /// ***************************************************************✅ Change Admin Status
  static Future<Map<String, dynamic>> updateStudentStatus(int studentId, int status) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/student/Status"),
        body: {'id': studentId.toString(), 'status': status.toString()},
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Status update failed: $e");
    }
  }

  /// *************************************** deleted student

  static Future<Map<String, dynamic>> deleteStudent(int studentId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/student/deleteStudentById"),
        headers: getHeaders(),
        body: {'studentId': studentId.toString()},
      );
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Delete student error: $e");
    }
  }

  /// *********************************************************************


  static Future<List<FeeStructure>> getFeeStructureByAdmin() async {
    final adminId = getAdminId();
    print("admoinId : $adminId}");
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/student_fee/allFeeByAdmin'),
        body: {
          "admin_id" : adminId ?? "NA",
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return (data['data'] as List).map((e) => FeeStructure.fromJson(e)).toList();
      } else {
        print("data['message']: ${data['message']}");
        throw Exception(data['message'] ?? 'Failed to fetch admin FeeStructure list');
      }
    } catch (e) {
      throw Exception("Error loading admin FeeStructure list: $e");
    }
  }

/// **********************************************************************************************

  static Future<Map<String, dynamic>> deleteFeeStructure(int feeId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/fee_structure/delete"),
        body: {
          'id': feeId.toString(),
        },
      );
       print("response.body ${response.body}");
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Delete FeeStructure error: $e");
    }
  }


/// **************************************************************************
  

  Future<List<PendingStudent>> fetchFeePendingStudents(String branchId) async {
    final url = Uri.parse("$baseUrl/student_fee/PendingList"); // Replace with your API URL

    final response = await http.post(url,body: {
      "branch_id": branchId.toString(),
    });

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final result = PendingStudentResponse.fromJson(jsonResponse);
      return result.data;
    } else {
      throw Exception('Failed to fetch pending students');
    }
  }

/// ***************************************** getStudent by id

  static Future<Student> getStudentDetailsById(String studentId) async {
    final url = Uri.parse("$baseUrl/student/GetStudentById");

    try {
      final response = await http.post(url, body: {
        "studentId": studentId,
      });

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final result = Student.fromJson(jsonResponse['data']);
        return result;
      } else {
        throw Exception('Failed to fetch student details');
      }
    } catch (e) {
      throw Exception("Network error: $e");
    }
  }

  
  /// ************************************ pay student fee

  static Future<Map<String, dynamic>> payFeeStudent({
    required String studentId,
    required String branchId,
    required String feeStructureId,
    required String paymentMode,
  }) async {
    final adminId = getAdminId();
    print("adminId : $adminId}");
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/student_fee/pay"),
        body: {
          "student_id": studentId,
          "branch_id": branchId,
          "admin_id": adminId,
          "fee_structure_id": feeStructureId,
          "payment_mode": paymentMode,
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        print("data['message']: ${data['message']}");
        throw Exception(data['message'] ?? 'Failed to fetch pay');
      }
    } catch (e) {
      throw Exception("Network error: $e");
    }
  }

  /// ************************************************ FEE STRUCTURE GET BY BRANCH ID 

  static Future<List<FeeStructure>> getFeeStructureByBranchID(String branchId) async {
      try{
        final response = await http.post(Uri.parse("$baseUrl/fee_structure/list"),
          body: {
          "branch_id": branchId.toString(),
          }
        );
        final data = jsonDecode(response.body);
        if (response.statusCode == 200 && data['success'] == true) {
          return (data['data'] as List).map((e) => FeeStructure.fromJson(e)).toList();
        } else {
          print("data['message']: ${data['message']}");
          throw Exception(data['message'] ?? 'Failed to FeeStructure list');
        }
      }catch(e){
        throw Exception("Network error: $e");
      }
  }


  /// **************************************************************


  static Future<List<FeeReceipt>> getAdminTransaction() async {
    final adminId = getAdminId();
    print("adminId: $adminId");

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/student_fee/FeeAdminHistory"),
        body: {
          "admin_id": adminId,
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final List<dynamic> list = data['data'];
        return list.map((e) => FeeReceipt.fromJson(e)).toList();
      } else {
        print("data['message']: ${data['message']}");
        throw Exception(data['message'] ?? 'Failed to fetch transactions');
      }
    } catch (e) {
      throw Exception("Network error: $e");
    }
  }



}
