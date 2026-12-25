import 'package:flutter/material.dart';
import '../widgets/curved_nav_bar.dart';
import 'dashboard_tab_wrapper.dart';
import 'products_tab.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'new_sale_screen.dart';

// The main app shell shown after login: bottom navigation with 4 tabs
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      // Home draws its own wave behind the nav bar.
      DashboardTabWrapper(),
      _aboveNavBar(ProductsTab()),
      _aboveNavBar(const HistoryScreen()),
      _aboveNavBar(ProfileScreen(key: UniqueKey())),
    ];
  }

  // Keeps a tab's content (lists, buttons, FABs) from hiding behind the nav bar.
  Widget _aboveNavBar(Widget child) {
    return Builder(
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: child,
          ),
        );
      },
    );
  }

  void _onNavTap(int index) {
    setState(() {
      // Refresh profile data when returning to the tab.
      if (index == 3) {
        _tabs[3] = _aboveNavBar(ProfileScreen(key: UniqueKey()));
      }
      _currentIndex = index;
    });
  }

  void _openNewSale() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewSaleScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Lets the page show through the notch and the rounded corners.
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: CurvedNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        onNewSale: _openNewSale,
      ),
    );
  }
}
