import 'package:flutter/material.dart';
import 'talent_common_room_screen.dart';
import 'talent_chat_list_screen.dart';
import 'talent_profile_screen.dart';
import 'talent_following_screen.dart';
import '../services/user_database.dart';
import 'login_screen.dart';

class TalentHomeScreen extends StatefulWidget {
  const TalentHomeScreen({super.key});

  @override
  State<TalentHomeScreen> createState() => _TalentHomeScreenState();
}

class _TalentHomeScreenState extends State<TalentHomeScreen> {

  int currentIndex = 1;

  // ✅ UPDATED SCREENS (ChatList instead of old chat)
  final List<Widget> screens = const [
    TalentFollowingScreen(),
    TalentCommonRoomScreen(),
    TalentChatListScreen(), // ✅ NEW FLOW ENTRY
    TalentProfileScreen(),
  ];

  void logout() {
    UserDatabase.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      // ✅ SMART APPBAR (CHAT TAB PE REMOVE)
      appBar: _buildAppBar(),

      body: SafeArea(
        child: screens[currentIndex],
      ),

      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ================= APP BAR =================

  PreferredSizeWidget? _buildAppBar() {

    // ❌ CHAT SCREEN PE HEADER NAHI (already inside)
    if (currentIndex == 2) return null;

    return AppBar(
      elevation: 1,
      backgroundColor: const Color(0xFF265DF5),
      title: const Text(
        "House of Projects",
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      actions: [
        IconButton(
          onPressed: logout,
          icon: const Icon(Icons.logout),
        )
      ],
    );
  }

  // ================= BOTTOM NAV =================

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) => setState(() => currentIndex = i),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF265DF5),
      unselectedItemColor: Colors.grey,

      items: const [

        BottomNavigationBarItem(
          icon: Icon(Icons.favorite_border),
          label: "Following",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.public),
          label: "Home",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          label: "Chats",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: "Profile",
        ),
      ],
    );
  }
}