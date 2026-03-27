import 'package:flutter/material.dart';
import 'rent_page.dart';
import 'wallet_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Gösterilecek sayfaların listesi
  final List<Widget> _pages = [
    const RentPage(),
    const WalletPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: "Kirala"),
          NavigationDestination(icon: Icon(Icons.wallet), label: "Cüzdanım"),
        ],
      ),
    );
  }
}