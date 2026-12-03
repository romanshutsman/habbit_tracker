import 'package:flutter/material.dart';
import 'package:habbit_tracker/core/core.dart';

class AppNavigationBar extends StatefulWidget {
  const AppNavigationBar({super.key, required this.onIndexChanged});

  final void Function(int) onIndexChanged;

  @override
  State<AppNavigationBar> createState() {
    return _AppNavigationBar();
  }
}

class _AppNavigationBar extends State<AppNavigationBar> {
  int currentIndex = Screen.home.index;

  void handleNavigation(int event) {
    setState(() {
      currentIndex = event;
    });
    widget.onIndexChanged(event);
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: screenTitles[Screen.home],
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: screenTitles[Screen.history],
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.check_circle),
          label: screenTitles[Screen.results],
        ),
      ],
      currentIndex: currentIndex,
      selectedItemColor: Colors.blueAccent,
      onTap: (i) => handleNavigation(i),
    );
  }
}
