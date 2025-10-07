import 'package:flutter/material.dart';
import 'package:todo_app/constants/colors.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key, required this.onLogout});

  final void Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: kScaffoldColor,
      child: Column(
        children: [
          const DrawerHeader(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  kSignInUpScaffoldColor,
                  Color.fromARGB(255, 19, 35, 73)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.work,
                  size: 48,
                  color: Colors.white70,
                ),
                SizedBox(width: 18),
                Text(
                  'List all your works',
                  style: TextStyle(color: Colors.white70, fontSize: 22),
                )
              ],
            ),
          ),
          const ListTile(
            leading: Icon(
              Icons.add_box,
              size: 26,
              color: kPrimaryColor,
            ),
            title: Text("Add work",
                style: TextStyle(color: kPrimaryColor, fontSize: 20)),
          ),
          ListTile(
              leading: const Icon(
                Icons.logout,
                size: 26,
                color: kPrimaryColor,
              ),
              title: const Text(
                "Logout",
                style: TextStyle(color: kPrimaryColor, fontSize: 20),
              ),
              onTap: onLogout),
        ],
      ),
    );
  }
}
