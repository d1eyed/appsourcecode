import 'package:flutter/material.dart';
import 'package:firstproject/constants/app_colors.dart';
import 'package:firstproject/screens/dashboard_screen.dart';
import 'package:firstproject/screens/journal_screen.dart';
import 'package:firstproject/screens/weather_screen.dart';
import 'package:firstproject/screens/guitar_chords_screen.dart';
import 'package:firstproject/screens/placeholder_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _screens = [
    const DashboardScreen(),
    const JournalScreen(),
    const WeatherScreen(),
    const GuitarChordsScreen(),
    const PlaceholderScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primaryPurple,
        unselectedItemColor: AppColors.mediumGray,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Journal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud),
            label: 'Weather',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note),
            label: 'Chords',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'New',
          ),
        ],
      ),
    );
  }
}