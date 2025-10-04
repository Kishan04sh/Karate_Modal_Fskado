

import 'package:flutter/material.dart';
import '../Modal/ScreenRoutePage.dart';
import '../Widget/AppDrawer.dart';

class SuperAdminScreen extends StatefulWidget {
  final String userType;
  final Color backgroundColor;

  const SuperAdminScreen({
    super.key,
    required this.userType,
    required this.backgroundColor,
  });

  @override
  State<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends State<SuperAdminScreen> {
  late final List<SuperAdminOption> options;

  @override
  void initState() {
    super.initState();
    options = getOptionsByUserType(widget.userType);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "${widget.userType} Dashboard",
          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 19),
        ),
        backgroundColor: widget.backgroundColor,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      drawer: const AppDrawer(),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: GridView.builder(
          itemCount: options.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (_, index) {
            final item = options[index];
            return _buildGridItem(item);
          },
        ),
      ),
    );
  }

  Widget _buildGridItem(SuperAdminOption item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: item.color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: item.color.withOpacity(0.15),
              radius: 26,
              child: Icon(item.icon, size: 28, color: item.color),
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
