import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:salon_app/controller/working_controller.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/view/business_info.dart';
import 'package:salon_app/view/calender_view.dart';
import 'package:salon_app/view/change_passwordsetting.dart';
import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/login_screen.dart';
import 'package:salon_app/view/portfolieo_screeen.dart';
import 'package:salon_app/view/profile_screen.dart';
import 'package:salon_app/view/review_screen.dart';
import 'package:salon_app/view/service_screen.dart';
import 'package:salon_app/view/working_hour_view.dart';

import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/view/home_view.dart'; // adjust path if HomeView lives elsewhere

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selectedTab = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedTab,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeView()),
              );
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CalendarView()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ClientsView()),
              );
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AiMentorScreen(initialSelectedIndex: 3,)),
              );
              break;
            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ServicesProductScreen(),
                ),
              );
              break;
            case 5:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              break;
          }
        },
      ),
      backgroundColor: const Color(0xFFA467DC),

      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
              child: Column(
                children: [
                  // Header Card
                  _buildHeaderCard(),
                  const SizedBox(height: 12),

                  // Account Section
                  _buildSectionCard(
                    title: 'Account',
                    children: [
                      _buildSettingsItem(
                        icon: Icons.account_circle_outlined,
                        iconColor: const Color(0xFFEC4899),
                        iconBgColor: const Color(0xFFFCE7F3),
                        title: 'Edit Profile',
                        subtitle: 'Update personal info',
                        hoverColor: const Color(0xFFFDF2F8),
                        arrowColor: const Color(0xFFEC4899),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ProfileScreen()),
                          );
                        },
                      ),
                      _buildSettingsItem(
                        icon: Icons.vpn_key_outlined,
                        iconColor: const Color(0xFF9333EA),
                        iconBgColor: const Color(0xFFF3E8FF),
                        title: 'Change Password',
                        subtitle: 'Update security',
                        hoverColor: const Color(0xFFFAF5FF),
                        arrowColor: const Color(0xFF9333EA),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChangePasswordScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Business Section
                  _buildSectionCard(
                    title: 'Business',
                    titleIcon: Icons.business_outlined,
                    children: [
                      _buildSettingsItem(
                        icon: Icons.info_outline,
                        iconColor: const Color(0xFF2563EB),
                        iconBgColor: const Color(0xFFDBEAFE),
                        title: 'Business Info',
                        subtitle: 'Salon details',
                        hoverColor: const Color(0xFFEFF6FF),
                        arrowColor: const Color(0xFF2563EB),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BusinessInfoScreen(),
                            ),
                          );
                        },
                      ),
                      // In your settings screen, update the Review QR Code onTap:
                      _buildSettingsItem(
                        icon: Icons.star_border,
                        iconColor: const Color(0xFF4338CA),
                        iconBgColor: const Color(0xFFE0E7FF),
                        title: 'Review QR Code',
                        subtitle: 'Get customer reviews',
                        hoverColor: const Color(0xFFEEF2FF),
                        arrowColor: const Color(0xFF4338CA),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReviewQRScreen(
                                businessId: "123456",
                                businessName: "Our Salon",
                              ),
                            ),
                          );
                        },
                      ),
                      _buildSettingsItem(
                        icon: Icons.image_outlined,
                        iconColor: const Color(0xFF9333EA),
                        iconBgColor: const Color(0xFFF3E8FF),
                        title: 'Share Portfolio',
                        subtitle: 'Portfolio QR code',
                        hoverColor: const Color(0xFFFAF5FF),
                        arrowColor: const Color(0xFF9333EA),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PortfolioQRScreen(),
                            ),
                          );
                        },
                      ),
                      _buildSettingsItem(
                        icon: Icons.access_time,
                        iconColor: const Color(0xFF16A34A),
                        iconBgColor: const Color(0xFFDCFCE7),
                        title: 'Working Hours',
                        subtitle: 'Operating hours',
                        hoverColor: const Color(0xFFF0FDF4),
                        arrowColor: const Color(0xFF16A34A),
                        onTap: () {
                          // 🚀 यहाँ पर नेविगेशन सेटअप किया गया है
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChangeNotifierProvider(
                                create: (context) => WorkingHoursController(),
                                child: const WorkingHoursView(),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Notifications Section
                  _buildSectionCard(
                    title: 'Notifications',
                    titleIcon: Icons.notifications_none,
                    children: [
                      _buildSettingsItem(
                        icon: Icons.smartphone,
                        iconColor: const Color(0xFFEA580C),
                        iconBgColor: const Color(0xFFFFEDD5),
                        title: 'Push Notifications',
                        subtitle: 'App alerts',
                        hoverColor: const Color(0xFFFFF7ED),
                        arrowColor: const Color(0xFFEA580C),
                        onTap: () {},
                      ),
                      _buildSettingsItem(
                        icon: Icons.email_outlined,
                        iconColor: const Color(0xFF0D9488),
                        iconBgColor: const Color(0xFFCCFBF1),
                        title: 'Email Notifications',
                        subtitle: 'Email alerts',
                        hoverColor: const Color(0xFFF0FDFA),
                        arrowColor: const Color(0xFF0D9488),
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // About Section
                  _buildAboutCard(),
                  const SizedBox(height: 12),

                  // Logout Button
                  _buildLogoutButton(),
                ],
              ),
            ),

            // Bottom Navigation Bar
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF9333EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.settings, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'serif',
                ),
              ),
              Text(
                'Manage your account',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    IconData titleIcon = Icons.account_circle_outlined,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(titleIcon, color: const Color(0xFFEC4899), size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required Color hoverColor,
    required Color arrowColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: hoverColor,
        splashColor: hoverColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: const Color(0xFF9CA3AF),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF9FAFB), Color(0xFFF3F4F6)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.info_outline, color: Color(0xFFEC4899), size: 16),
              SizedBox(width: 6),
              Text(
                'About',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildAboutRow('Version', null, '1.0.0'),
          const SizedBox(height: 8),
          _buildAboutRow('Account Type', 'owner', null),
          const SizedBox(height: 8),
          _buildAboutRow('Member Since', null, 'Jun 2026'),
        ],
      ),
    );
  }

  Widget _buildAboutRow(String label, String? badge, String? value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4B5563),
          ),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEC4899), Color(0xFF9333EA)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        if (value != null)
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Logout"),
                content: const Text("Are you sure you want to logout?"),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("No"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red, // Yes button red background
                      foregroundColor: Colors.white,
                    ),

                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    child: const Text("Yes"),
                  ),
                ],
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.logout, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}