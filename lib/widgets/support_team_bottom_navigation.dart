import 'package:flutter/material.dart';
import 'package:liquid_bottom_nav_bar/liquid_bottom_nav_bar.dart';

class SupportTeamBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const SupportTeamBottomNav({
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  static const items = <LiquidNavItem>[
    LiquidNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    LiquidNavItem(
      icon: Icons.confirmation_number_outlined,
      activeIcon: Icons.confirmation_number_rounded,
      label: 'Tickets',
    ),
    LiquidNavItem(
      icon: Icons.person_add_alt_1_outlined,
      activeIcon: Icons.person_add_alt_1_rounded,
      label: 'Register',
    ),
    LiquidNavItem(
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
      label: 'Referrals',
    ),
    LiquidNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final validIndex = (selectedIndex >= 0 && selectedIndex < items.length)
        ? selectedIndex
        : 0;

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
              liquidColor: const Color(0xFF7E22CE),
              activeIconColor: Colors.white,
              inactiveIconColor: Colors.white.withOpacity(0.85),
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
