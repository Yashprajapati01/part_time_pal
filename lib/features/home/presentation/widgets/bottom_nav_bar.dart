import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;

  const BottomNavBar({super.key, this.currentIndex = 0});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.currentIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/activity-center');
        break;
      case 2:
        context.go('/notifications');
        break;
      case 3:
        context.go('/profile');
        break;
      case 4:
        context.go('/chat');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Use shorter labels on small screens
    final isSmallScreen = screenWidth < 360;
    final labels = isSmallScreen
        ? ['Home', 'Activity', 'Alerts', 'Profile', 'Chat']
        : ['Home', 'Activity', 'Notifications', 'Profile', 'Chat'];

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: isSmallScreen ? 60 : 65,
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 4 : 8,
            vertical: isSmallScreen ? 6 : 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.home_rounded,
                label: labels[0],
                index: 0,
                colorScheme: colorScheme,
                isSmallScreen: isSmallScreen,
              ),
              _buildNavItem(
                icon: Icons.list_alt_rounded,
                label: labels[1],
                index: 1,
                colorScheme: colorScheme,
                isSmallScreen: isSmallScreen,
              ),
              _buildNavItem(
                icon: Icons.notifications_rounded,
                label: labels[2],
                index: 2,
                colorScheme: colorScheme,
                isSmallScreen: isSmallScreen,
              ),
              _buildNavItem(
                icon: Icons.person_rounded,
                label: labels[3],
                index: 3,
                colorScheme: colorScheme,
                isSmallScreen: isSmallScreen,
              ),
              _buildNavItem(
                icon: Icons.chat_bubble_rounded,
                label: labels[4],
                index: 4,
                colorScheme: colorScheme,
                isSmallScreen: isSmallScreen,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required ColorScheme colorScheme,
    required bool isSmallScreen,
  }) {
    final isSelected = _selectedIndex == index;
    final fontSize = isSmallScreen ? 9.0 : 10.0;
    final iconSize = isSmallScreen ? 22.0 : 24.0;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
              size: iconSize,
            ),
            SizedBox(height: isSmallScreen ? 2 : 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                  fontFamily: GoogleFonts.poppins().fontFamily,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

