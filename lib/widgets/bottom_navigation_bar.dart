import 'package:flutter/material.dart';
import '../screens/home_feed.dart';
import '../screens/search_screen.dart';
import '../screens/create_post_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';

class SkillNetBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const SkillNetBottomNavigationBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.grey,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_filled, size: 24),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search, size: 24),
          label: 'Search',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add, size: 28),
          label: 'Create',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications_none, size: 24),
          label: 'Notifications',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline, size: 24),
          label: 'Profile',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            if (currentIndex != 0) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeFeed()),
              );
            }
            break;
          case 1:
            if (currentIndex != 1) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            }
            break;
          case 2:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CreatePostScreen()),
            );
            break;
          case 3:
            if (currentIndex != 3) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsScreen()),
              );
            }
            break;
          case 4:
            if (currentIndex != 4) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            }
            break;
        }
      },
    );
  }
}
