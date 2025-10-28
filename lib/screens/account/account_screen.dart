import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gemini_provider/screens/account/setting_screen.dart';
import 'package:gemini_provider/screens/login_sign_up/login_screen.dart';
import 'package:gemini_provider/screens/nav_mainscreen/archive_screen.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

import '../../models/note_provider.dart';
import 'notification.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}
void _onLogoutPressed(BuildContext context) async {
  final provider = context.read<NoteProvider>();

  await provider.signOut();

  // Navigate to the login/auth screen and prevent going back
  if (context.mounted) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
    );
  }
}

class _AccountScreenState extends State<AccountScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: 30,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    pushScreenWithoutNavBar(context, const SettingsScreen());
                  },
                  icon: const Icon(
                    Icons.settings,
                  ),
                ),
                const Text("Account"),
                IconButton(
                  onPressed: () {
                    pushScreenWithoutNavBar(
                      context,
                      const NotificationScreen(),
                    );
                  },
                  icon: const Icon(Icons.notifications),
                ),
              ],
            ),
            const SizedBox(
              height: 25,
            ),
            const CircleAvatar(
              radius: 51,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.cyan,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            const Text('Okediji Emmanuel', style: TextStyle()),
            const SizedBox(
              height: 20,
            ),
            const Text('okedijiemmanuel@gmail.com'),
            const SizedBox(
              height: 25,
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: const BorderSide(
                  color: Colors.black,
                  width: 1,
                ),
              ),
              title: const Text("Edit Profile"),
              leading: SvgPicture.asset('assets/images/edit.svg'),
              trailing: const Icon(Icons.arrow_forward_ios_outlined),
            ),
            ListTile(
              onTap: () =>
                  pushScreenWithoutNavBar(context, const ArchiveScreen()),
              title: const Text("Archives"),
              leading: const Icon(Icons.archive_outlined),
              trailing: const Icon(Icons.arrow_forward_ios_outlined),
            ),
            const ListTile(
              title: Text("Help and Support"),
              leading: Icon(Icons.logout_outlined),
              trailing: Icon(Icons.arrow_forward_ios_outlined),
            ),
            const ListTile(
              title: Text("Theme"),
              leading: Icon(Icons.logout_outlined),
              trailing: Icon(Icons.arrow_forward_ios_outlined),
            ),
            const Divider(),
            ListTile(
              onTap: () => _onLogoutPressed(context),
              title: const Text("Log out"),
              leading: const Icon(Icons.logout_outlined),
              trailing: const Icon(Icons.arrow_forward_ios_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
