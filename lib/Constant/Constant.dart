import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Screen/SuperAdminScreen.dart';
import '../Utility/AppSnackbar.dart';

String formatDateTime(String rawDate) {
  try {
    final dateTime = DateTime.parse(rawDate);
    return DateFormat('dd-MM-yyyy, hh:mm a').format(dateTime);
  } catch (e) {
    return rawDate;
  }
}


final Map<String, Color> colorOptions = {
  // Basic Colors
  "Red": Colors.red,
  "Green": Colors.green,
  "Blue": Colors.blue,
  "Yellow": Colors.yellow,
  "Black": Colors.black,
  "White": Colors.white,
  "Orange": Colors.orange,
  "Purple": Colors.purple,
  "Pink": Colors.pink,
  "Cyan": Colors.cyan,
  "Teal": Colors.teal,
  "Indigo": Colors.indigo,

  "Brown": Colors.brown,
  "Brown 900": Colors.brown.shade900,
  "Brown 800": Colors.brown.shade800,
  "Brown 700": Colors.brown.shade700,

  "Grey 200": Colors.grey.shade200,
  "Grey 700": Colors.grey.shade700,
  "Grey 800": Colors.grey.shade800,
  "Grey 900": Colors.grey.shade900,

  // Darker Shades (700, 800, 900 etc)
  "Red 700": Colors.red.shade700,
  "Red 800": Colors.red.shade800,
  "Red 900": Colors.red.shade900,

  "Green 700": Colors.green.shade700,
  "Green 800": Colors.green.shade800,
  "Green 900": Colors.green.shade900,

  "Blue 700": Colors.blue.shade700,
  "Blue 800": Colors.blue.shade800,
  "Blue 900": Colors.blue.shade900,

  "Orange 700": Colors.orange.shade700,
  "Orange 800": Colors.orange.shade800,
  "Orange 900": Colors.orange.shade900,

  "Purple 700": Colors.purple.shade700,
  "Purple 800": Colors.purple.shade800,
  "Purple 900": Colors.purple.shade900,

  "Pink 700": Colors.pink.shade700,
  "Pink 800": Colors.pink.shade800,
  "Pink 900": Colors.pink.shade900,

  "Brown 700": Colors.brown.shade700,
  "Brown 800": Colors.brown.shade800,
  "Brown 900": Colors.brown.shade900,

  "Indigo 700": Colors.indigo.shade700,
  "Indigo 800": Colors.indigo.shade800,
  "Indigo 900": Colors.indigo.shade900,

  "Teal 700": Colors.teal.shade700,
  "Teal 800": Colors.teal.shade800,
  "Teal 900": Colors.teal.shade900,

  "Cyan 700": Colors.cyan.shade700,
  "Cyan 800": Colors.cyan.shade800,
  "Cyan 900": Colors.cyan.shade900,


};


void navigateToDashboard(bool isSuperAdmin) {
  String userType = isSuperAdmin ? 'Super Admin' : 'Admin';
  Color backgroundColor = isSuperAdmin ? Colors.blue[900]! : Colors.green[800]!;

  Get.offAll(() => SuperAdminScreen(
    userType: userType,
    backgroundColor: backgroundColor,
  ));
}

/// ********************************************

void launchPhone(String phoneNumber) async {
  final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);

  if (await canLaunchUrl(phoneUri)) {
    await launchUrl(phoneUri);
  } else {
    print('❌ Could not launch $phoneUri');
    AppSnackbar.show(
      title: "Error",
      message: "Unable to launch phone dialer.",
      type: SnackbarType.error,
    );
  }
}



/// ***********************************************