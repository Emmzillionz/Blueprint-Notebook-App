import 'package:flutter/material.dart';
import 'package:gemini_provider/screens/nav_mainscreen/home_note.dart';

import '../account/account_screen.dart';

// Main screen with conditional bottom nav bar
class NavMainScreen extends StatefulWidget {
  const NavMainScreen({super.key});

  @override
  _NavMainScreenState createState() => _NavMainScreenState();
}

class _NavMainScreenState extends State<NavMainScreen> {
  ThemeMode _themeMode = ThemeMode.light;
  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  int _currentIndex = 0;
  void _onNavItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      const HomeNote(),
      const AccountScreen(),
    ];
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onNavItemTapped: _onNavItemTapped,
      ),
    );
  }
}

// Custom Bottom Navigation Bar
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavItemTapped;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onNavItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: const Color(0xFF4FC3F7),
      unselectedItemColor: Theme.of(context).iconTheme.color,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      onTap: onNavItemTapped,
      items: [
        BottomNavigationBarItem(
          icon: Icon(
            currentIndex == 0 ? Icons.home : Icons.home_outlined,
            color: currentIndex == 0 ? const Color(0xFF4FC3F7) : Theme.of(context).iconTheme.color,
            size: 22,
          ),
          label: 'Chart',
        ),
        BottomNavigationBarItem(
          icon: Icon(
            currentIndex == 1
                ? Icons.account_circle
                : Icons.account_circle_outlined,
            color: currentIndex == 1 ? const Color(0xFF4FC3F7) : Theme.of(context).iconTheme.color,
            size: 22,
          ),
          label: 'Account',
        ),
      ],
    );
  }
}
