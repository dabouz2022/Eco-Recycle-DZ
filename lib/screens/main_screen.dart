import 'package:flutter/material.dart';
import 'home_page.dart';
import 'map_page.dart';
import 'impact_page.dart';
import 'marketplace_page.dart';
import 'wallet_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const RecyclingHomePage(),
    const MapPage(),
    const ImpactPage(),
    const MarketplacePage(),
    const WalletPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        height: 60,
        margin: EdgeInsets.fromLTRB(
            30, 0, 30, 20 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(0, Icons.home_outlined, Icons.home),
            _buildNavItem(1, Icons.map_outlined, Icons.map),
            _buildNavItem(2, Icons.eco_outlined, Icons.eco),
            _buildNavItem(3, Icons.store_outlined, Icons.store),
            _buildNavItem(4, Icons.account_balance_wallet_outlined,
                Icons.account_balance_wallet),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData selectedIcon) {
    final isSelected = _selectedIndex == index;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 50,
        height: 60,
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isSelected ? 45 : 40,
          height: 32,
          decoration: BoxDecoration(
            color: isSelected ? theme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            isSelected ? selectedIcon : icon,
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.grey : Colors.grey[600]),
            size: 24,
          ),
        ),
      ),
    );
  }
}
