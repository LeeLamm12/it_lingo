import 'package:material_ui/material_ui.dart';

import 'home_screen.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';
import 'tools_screen.dart';

/// Khung chính của ứng dụng với 4 tab ở BottomNavigationBar.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _animateHome = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: [
        HomeScreen(animateEntrance: _animateHome),
        QuizScreen(onHome: () => setState(() => _currentIndex = 0)),
        const ToolsScreen(),
        const SettingsScreen(),
      ][_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            if (_currentIndex == 0 && index != 0) _animateHome = false;
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz_outlined),
            activeIcon: Icon(Icons.quiz),
            label: 'Học',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build_outlined),
            activeIcon: Icon(Icons.build),
            label: 'Công cụ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Cài đặt',
          ),
        ],
      ),
    );
  }
}
