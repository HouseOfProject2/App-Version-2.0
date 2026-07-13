import 'package:flutter/material.dart';
import 'post_project_screen.dart';
import 'explorer_projects_screen.dart';
import 'explorer_profile_screen.dart';
import 'explorer_chat_list_screen.dart';


class ExplorerHomeScreen extends StatefulWidget {
  const ExplorerHomeScreen({super.key});

  @override
  State<ExplorerHomeScreen> createState() => _ExplorerHomeScreenState();
}

class _ExplorerHomeScreenState extends State<ExplorerHomeScreen> {

  // ================= STATE =================

  int selectedIndex = 0;

  late final List<Widget> _screens;

  // ================= INIT =================

  @override
  void initState() {
    super.initState();
    _initializeScreens();
  }

  void _initializeScreens() {

    _screens = [
      const ExplorerProjectsScreen(),
      const PostProjectScreen(),
      const ExplorerChatListScreen(),
      const ExplorerProfileScreen(),
    ];
  }

  // ================= SCREEN HANDLING =================

  Widget _getHomeScreen() {
    return _screens[0];
  }

  Widget _getPostScreen() {
    return _screens[1];
  }

  Widget _getChatScreen() {
    return _screens[2];
  }

  Widget _getProfileScreen() {
    return _screens[3];
  }

  Widget getScreen() {

    if (selectedIndex == 0) {
      return _getHomeScreen();
    }

    if (selectedIndex == 1) {
      return _getPostScreen();
    }

    if (selectedIndex == 2) {
      return _getChatScreen();
    }

    if (selectedIndex == 3) {
      return _getProfileScreen();
    }

    return _getHomeScreen();
  }

  // ================= TITLE HANDLING =================

  String _getHomeTitle() {
    return "Your Projects";
  }

  String _getPostTitle() {
    return "Post Project";
  }

  String _getChatTitle() {
    return "Chats";
  }

  String _getProfileTitle() {
    return "Profile";
  }

  String getTitle() {

    if (selectedIndex == 0) {
      return _getHomeTitle();
    }

    if (selectedIndex == 1) {
      return _getPostTitle();
    }

    if (selectedIndex == 2) {
      return _getChatTitle();
    }

    if (selectedIndex == 3) {
      return _getProfileTitle();
    }

    return "";
  }

  // ================= NAVIGATION =================

  void _onHomeTap() {
    _updateIndex(0);
  }

  void _onPostTap() {
    _updateIndex(1);
  }

  void _onChatTap() {
    _updateIndex(2);
  }

  void _onProfileTap() {
    _updateIndex(3);
  }

  void _updateIndex(int index) {

    if (index == selectedIndex) return;

    setState(() {
      selectedIndex = index;
    });
  }

  void onTabTapped(int index) {

    if (index == 0) {
      _onHomeTap();
      return;
    }

    if (index == 1) {
      _onPostTap();
      return;
    }

    if (index == 2) {
      _onChatTap();
      return;
    }

    if (index == 3) {
      _onProfileTap();
      return;
    }
  }

  // ================= BACK HANDLING =================

  Future<bool> _handleBackPress() async {

    if (selectedIndex != 0) {

      setState(() {
        selectedIndex = 0;
      });

      return false;
    }

    return true;
  }

  // ================= APPBAR =================

  PreferredSizeWidget _buildAppBar() {

    return AppBar(
      backgroundColor: const Color(0xFF265DF5),
      title: Text(getTitle()),
    );
  }

  // ================= BODY =================

  Widget _buildBody() {

    return IndexedStack(
      index: selectedIndex,
      children: _screens,
    );
  }

  // ================= BOTTOM NAV =================

  BottomNavigationBar _buildBottomNav() {

    return BottomNavigationBar(

      currentIndex: selectedIndex,

      selectedItemColor: const Color(0xFF265DF5),
      unselectedItemColor: Colors.grey,

      type: BottomNavigationBarType.fixed,

      onTap: onTabTapped,

      items: const [

        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: "Home",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.add_circle),
          label: "Post",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.chat),
          label: "Chats",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: "Profile",
        ),
      ],
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {

    return WillPopScope(

      onWillPop: _handleBackPress,

      child: Scaffold(

        appBar: _buildAppBar(),

        body: _buildBody(),

        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }
}