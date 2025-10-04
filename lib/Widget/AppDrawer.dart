import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Login_Screen.dart';
import '../Utility/AppSnackbar.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final box = GetStorage();
  late final String name;
  late final String email;
  late final String isAdminType;

  @override
  void initState() {
    super.initState();
    name = box.read('name') ?? "John Doe";
    email = box.read('userEmail') ?? "john@example.com";
    isAdminType = box.read('isSuperAdmin') == "Yes" ? "Super Admin" : "Admin";
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildDrawerItems()),
          _buildFooterLinks(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return UserAccountsDrawerHeader(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF003366), Color(0xFF004080)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),

      accountName: Row(
        children: [

          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(color: Colors.black45, offset: Offset(0, 1), blurRadius: 2),
                ],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange[700],
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            child: Text(
              isAdminType,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ),

          const SizedBox(width: 30),
        ],
      ),





      accountEmail: Text(
        email,
        style: const TextStyle(color: Colors.white70, fontSize: 13),
        overflow: TextOverflow.ellipsis,
      ),
      currentAccountPicture: const CircleAvatar(
        backgroundImage: AssetImage("assets/img/man.png"),
      ),
    );
  }

  Widget _buildDrawerItems() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      children: [
        _buildSectionTitle("Support"),
        _buildDrawerItem(Icons.contacts, "Contact Us", () {}),
        _buildDrawerItem(Icons.support_agent, "Help & Support", () {}),
        _buildDrawerItem(Icons.notifications_active, "Notification Settings", () {}),
        _buildDrawerItem(Icons.question_answer, "FAQ", () {}),
        _buildDivider(),

        _buildSectionTitle("Account"),
        _buildDrawerItem(Icons.logout, "Logout", _showLogoutDialog),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 14, top: 10, bottom: 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue[900]),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 16, thickness: 0.7, color: Color(0xFF26A69A));
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        backgroundColor: const Color(0xFF003366),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                ),
                onPressed: () => Get.back(),
                child: Text('No', style: TextStyle(color: Colors.red[900])),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () {
                  box.erase();
                  Get.offAll(() => LoginScreen());
                },
                child: const Text('Yes', style: TextStyle(color: Colors.green)),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFooterLinks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          const Divider(thickness: 0.5, color: Colors.grey),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildLink("Terms", "https://mypremises.in/Term_Conditon.html"),
              _buildCircle(),
              _buildLink("Privacy", "https://mypremises.in/Privacy_Policy.html"),
              _buildCircle(),
              _buildLink("Refund", "https://mypremises.in/Refund_policy.html"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircle() {
    return CircleAvatar(
      backgroundColor: Colors.blue[900],
      radius: 2.5,
    );
  }

  Widget _buildLink(String text, String url) {
    return InkWell(
      onTap: () => _launchURL(url),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xffb76502),
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppSnackbar.show(
        title: "Error",
        message: "Could not launch $url",
        type: SnackbarType.error,
      );

    }
  }
}
