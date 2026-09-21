import 'package:flutter/material.dart';
import 'package:liquid_bottom_nav_bar/liquid_bottom_nav_bar.dart';
import 'package:salon_app/utils/app_colours.dart';

class BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const BottomNav({required this.selectedIndex, required this.onTap, super.key});

  static const items = <LiquidNavItem>[
    LiquidNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    LiquidNavItem(
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
      label: 'Calendar',
    ),
    LiquidNavItem(
      icon: Icons.people_outline,
      activeIcon: Icons.people_rounded,
      label: 'Clients',
    ),
    LiquidNavItem(
      icon: Icons.lightbulb_outline_rounded,
      activeIcon: Icons.lightbulb_rounded,
      label: 'AI Mentor',
    ),
    LiquidNavItem(
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
      label: 'Shop',
    ),
    LiquidNavItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final validIndex = (selectedIndex >= 0 && selectedIndex < items.length) ? selectedIndex : 0;

    return Container(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: LiquidBottomNavBar(
            currentIndex: validIndex,
            items: items,
            onTap: onTap,
            onDrag: onTap,
            showLabel: true,
            height: 65,
            blurSigma: 12,
            style: LiquidNavStyle(
              containerColor: Colors.white.withOpacity(0.25),
              liquidColor: AppColors.pink500,
              activeIconColor: Colors.white,
              inactiveIconColor: Colors.white.withOpacity(0.9),
              borderRadius: const BorderRadius.all(Radius.circular(32)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}