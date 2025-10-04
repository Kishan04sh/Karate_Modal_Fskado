import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'Constant/Constant.dart';
import 'Login_screen.dart';
import 'Screen/SuperAdminScreen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashScreenController controller = Get.put(SplashScreenController());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            color: Colors.white24
          // gradient: AppStyles.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [


              ScaleTransition(
                scale: controller.scaleAnimation,
                child: ClipOval(
                  child: Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: Image.asset(
                      "assets/img/logo.png",
                      width: 200, // Adjust size
                      height: 200,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),


            ],
          ),
        ),
      ),
    );
  }
}


class SplashScreenController extends GetxController with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<double> scaleAnimation;
  RxString loginStatus = ''.obs;
  final GetStorage _storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    scaleAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.fastOutSlowIn,
    );
    checkLoginStatus();
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }


  Future<void> checkLoginStatus() async {
    bool isLoggedIn = _storage.read('isLoggedIn') ?? false;
    String? userEmail = _storage.read('userEmail');
    bool isSuperAdmin = _storage.read('isSuperAdmin')?.toString().toLowerCase() == 'yes';

    Timer(const Duration(seconds: 3), () {
      if (isLoggedIn && (userEmail?.isNotEmpty ?? false)) {
        navigateToDashboard(isSuperAdmin);
      } else {
        Get.offAll(() => LoginScreen());
      }
    });
  }



}


