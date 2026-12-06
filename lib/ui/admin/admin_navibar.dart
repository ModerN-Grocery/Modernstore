import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:modern_grocery/ui/admin/admin_category.dart';
import 'package:modern_grocery/ui/admin/admin_product.dart';
import 'package:modern_grocery/ui/admin/admin_stock.dart';
import 'package:modern_grocery/ui/admin/dashboard.dart';
import 'package:modern_grocery/ui/admin/order_history.dart';
import 'package:modern_grocery/widgets/responsive.dart';

class AdminNavibar extends StatefulWidget {
  const AdminNavibar({super.key});

  @override
  State<AdminNavibar> createState() => _AdminNavibarState();
}

class _AdminNavibarState extends State<AdminNavibar> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    Dashboard(),
    AdminProduct(),
    AdminCategory(),
    AdminStock(),
    OrderHistory(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  BottomNavigationBarItem _buildNavItem({
    required String assetPath,
    required String label,
    required bool isSelected,
    IconData? fallbackIcon,
  }) {
    return BottomNavigationBarItem(
      icon: SvgPicture.asset(
        assetPath,
        width: 24,
        height: 24,
        color: isSelected ? Colors.black : Colors.grey,
        placeholderBuilder: (context) => Icon(
            fallbackIcon ?? Icons.image_not_supported,
            color: isSelected ? Colors.black : Colors.grey),
      ),
      label: label,
    );
  }

  NavigationRailDestination _buildRailItem({
    required String assetPath,
    required String label,
    required bool isSelected,
    IconData? fallbackIcon,
  }) {
    return NavigationRailDestination(
      icon: SvgPicture.asset(
        assetPath,
        width: 24,
        height: 24,
        color: isSelected ? Colors.black : Colors.grey,
        placeholderBuilder: (context) => Icon(
            fallbackIcon ?? Icons.image_not_supported,
            color: isSelected ? Colors.black : Colors.grey),
      ),
      label: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = Responsive.isWide(context);
    return Scaffold(
      backgroundColor: const Color(0xffF5E9B5),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onItemTapped,
                  backgroundColor: const Color(0xffF5E9B5),
                  indicatorColor: Colors.black.withValues(alpha: 0.12),
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(color: Colors.black),
                  unselectedIconTheme: const IconThemeData(color: Colors.grey),
                  selectedLabelTextStyle: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 12),
                  unselectedLabelTextStyle:
                      const TextStyle(color: Colors.grey, fontSize: 12),
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.home_filled),
                      label: Text('Dashboard'),
                    ),
                    _buildRailItem(
                      assetPath: 'assets/ap.svg',
                      label: 'Product',
                      isSelected: _selectedIndex == 1,
                      fallbackIcon: Icons.shopping_bag,
                    ),
                    _buildRailItem(
                      assetPath: 'assets/Vector (2).svg',
                      label: 'Category',
                      isSelected: _selectedIndex == 2,
                      fallbackIcon: Icons.category,
                    ),
                    _buildRailItem(
                      assetPath: 'assets/Vector (1).svg',
                      label: 'Stock',
                      isSelected: _selectedIndex == 3,
                      fallbackIcon: Icons.inventory,
                    ),
                    _buildRailItem(
                      assetPath: 'assets/Vector.svg',
                      label: 'Orders',
                      isSelected: _selectedIndex == 4,
                      fallbackIcon: Icons.receipt_long,
                    ),
                  ],
                ),
                const VerticalDivider(
                    thickness: 1, width: 1, color: Color(0x26000000)),
                Expanded(child: _pages[_selectedIndex]),
              ],
            )
          : _pages[_selectedIndex],
      bottomNavigationBar: isWide
          ? null
          : Theme(
              data: Theme.of(context).copyWith(
                canvasColor: const Color(0xffF5E9B5),
              ),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                selectedItemColor: Colors.black,
                unselectedItemColor: Colors.grey,
                onTap: _onItemTapped,
                type: BottomNavigationBarType.fixed,
                elevation: 8,
                items: <BottomNavigationBarItem>[
                  const BottomNavigationBarItem(
                    icon: Icon(Icons.home_filled),
                    label: 'Dashboard',
                  ),
                  _buildNavItem(
                    assetPath: 'assets/ap.svg',
                    label: 'Product',
                    isSelected: _selectedIndex == 1,
                    fallbackIcon: Icons.shopping_bag,
                  ),
                  _buildNavItem(
                    assetPath: 'assets/Vector (2).svg',
                    label: 'Category',
                    isSelected: _selectedIndex == 2,
                    fallbackIcon: Icons.category,
                  ),
                  _buildNavItem(
                    assetPath: 'assets/Vector (1).svg',
                    label: 'Stock',
                    isSelected: _selectedIndex == 3,
                    fallbackIcon: Icons.inventory,
                  ),
                  _buildNavItem(
                    assetPath: 'assets/Vector.svg',
                    label: 'Orders',
                    isSelected: _selectedIndex == 4,
                    fallbackIcon: Icons.receipt_long,
                  ),
                ],
              ),
            ),
    );
  }
}
