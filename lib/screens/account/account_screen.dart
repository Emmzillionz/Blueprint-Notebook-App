import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gemini_provider/screens/account/setting_screen.dart';
import 'package:gemini_provider/screens/login_sign_up/login_screen.dart';
import 'package:gemini_provider/screens/account/archive_screen.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

import '../../provider/note_provider.dart';
import '../../provider/theme_provider.dart';
import 'notification.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 30),
        child: Column(
          children: [
            // Top bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    pushScreenWithoutNavBar(context, const SettingsScreen());
                  },
                  icon: Icon(Icons.settings_outlined,
                      color: Theme.of(context).iconTheme.color),
                ),
                Text(
                  "Account",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                IconButton(
                  onPressed: () {
                    pushScreenWithoutNavBar(
                        context, const NotificationScreen());
                  },
                  icon: Icon(Icons.notifications_outlined,
                      color: Theme.of(context).iconTheme.color),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Avatar
            CircleAvatar(
              radius: 51,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            // Email and Name
            Text(
              'Email: ${user?.email ?? 'No email'}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 20),
            Text(
              'Name: ${user?.displayName ?? 'No name set'}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontSize: 18),
            ),

            const SizedBox(height: 25),

            // List items
            _buildListTile(context, "Profile Details", Icons.person_2_outlined),
            _buildListTile(
              context,
              "Archives",
              Icons.archive_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ArchiveScreen(),
                  ),
                );
              },
            ),
            _buildListTile(context, "Help and Support", Icons.help_outline),

            // Theme toggle
            ListTile(
              title: const Text("Theme"),
              leading: const Icon(Icons.brightness_6_outlined),
              trailing: Switch(
                value: themeProvider.isDarkMode,
                onChanged: themeProvider.toggleTheme,
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ),

            const Divider(),

            // Logout
            ListTile(
              onTap: ()  =>  showDialog<bool>(
                context: context,
                builder: (context) =>
                  AlertDialog( title: const Text("Delete Note"),
                    content: const Text("Are you sure you want to log out? "
                        "Once you log out, you will need to log in back with your email and password.",),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => _onLogoutPressed(context),
                        child: const Text("log out", style: TextStyle(color: Colors.red)),
                      ),
                    ],),
                 ),
                title: const Text("Log out"),
              leading: const Icon(Icons.logout_outlined),
              trailing: const Icon(Icons.arrow_forward_ios_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, String title, IconData icon,
      {VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      title: Text(title),
      leading: Icon(icon),
      trailing: const Icon(Icons.arrow_forward_ios_outlined),
    );
  }

  void _onLogoutPressed(BuildContext context) async {
    final provider = context.read<NoteProvider>();
    await provider.signOut();

    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    } else{

    }
  }
}

