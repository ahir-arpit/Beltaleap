import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/profile_controller.dart';
import 'package:salon_app/controller/working_controller.dart';
import 'package:salon_app/view/portfolieo_item.dart';
import 'package:salon_app/view/portfolieo_screeen.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/view/edit_profile_screen.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';

import 'package:salon_app/view/profile_card_fixed.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _gradientColors = [Color(0xFF752FED), Color(0xFF9125BF)];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<ProfileController>().getProfile();
        if (context.read<WorkingHoursController>().businessData == null) {
          context.read<WorkingHoursController>().fetchBusinessData();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProfileController>();

    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 100),
          child: Column(
            children: [
              _buildProfileCard(controller),
              const SizedBox(height: 10),
              _buildContactCard(controller),
              const SizedBox(height: 10),
              _buildPortfolioCard(controller),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Profile Header Card ───────────────────────────────────────────────────
  Widget _buildProfileCard(ProfileController controller) {
    final authUser = context.watch<AuthController>().user;
    final p = controller.profileModel;
    final map = {
      'name': (p?.name != null && p!.name!.trim().isNotEmpty)
          ? p.name
          : (authUser?.name ?? 'No Name'),
      'email': (p?.email != null && p!.email!.trim().isNotEmpty)
          ? p.email
          : (authUser?.email ?? 'No Email'),
      'phone': (p?.phone != null && p!.phone!.trim().isNotEmpty)
          ? p.phone
          : (authUser?.phone ?? 'No Phone'),
      'profileImage': p?.profileImage ?? authUser?.avatarUrl,
      'bannerImage': p?.bannerImage,
      'businessName': p?.businessName ?? 'Beauty Services',
      'location': p?.location ?? 'Location',
    };

    return ProfileCardFixed(
      apiBaseUrl: 'https://beautyleap.onrender.com',
      profile: map,
      onShare: () {
        final user = context.read<AuthController>().user;
        final String bId = user?.effectiveBusinessId ?? '';
        if (bId.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PortfolioQRScreen(businessId: bId),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to load business details.'),
            ),
          );
        }
      },
      onEdit: () {
        final user = context.read<AuthController>().user;
        if (user != null) {
          final allowed = checkPermission(
            context: context,
            user: user,
            permission: AppPermissions.canEditProfile,
            deniedMessage: 'You do not have permission to edit profile',
            disabledMessage: 'Profile editing has been disabled',
          );
          if (!allowed) return;
        }
        _openEditProfileScreen(controller);
      },
    );
  }

  // ─── Contact Card ──────────────────────────────────────────────────────────
  Widget _buildContactCard(ProfileController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDE9FE), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: _gradientColors),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.phone, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 8),
              const Text(
                'Contact',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildContactRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: controller.profileModel?.location ?? 'No Location',
          ),
          const SizedBox(height: 6),
          _buildContactRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: controller.profileModel?.phone ?? 'No Phone',
          ),
          const SizedBox(height: 6),
          _buildContactRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: controller.profileModel?.email ?? 'No Email',
          ),
          const SizedBox(height: 6),
          _buildTodayRow(),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF6B7280), size: 12),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodayRow() {
    final workingCtrl = context.watch<WorkingHoursController>();
    final businessData = workingCtrl.businessData;

    String statusText = 'Not set';
    Color dotColor = const Color(0xFF22C55E);

    if (workingCtrl.isLoading && businessData == null) {
      statusText = 'Loading...';
    } else if (businessData != null && businessData.businessHours.isNotEmpty) {
      const daysMap = {
        1: 'monday',
        2: 'tuesday',
        3: 'wednesday',
        4: 'thursday',
        5: 'friday',
        6: 'saturday',
        7: 'sunday',
      };
      final todayKey = daysMap[DateTime.now().weekday] ?? 'monday';
      final dayHour = businessData.businessHours[todayKey];

      if (dayHour == null) {
        statusText = 'Not set';
      } else if (dayHour.closed) {
        statusText = 'Closed';
        dotColor = const Color(0xFFEF4444);
      } else {
        final open = dayHour.open.isNotEmpty ? dayHour.open : '09:00';
        final close = dayHour.close.isNotEmpty ? dayHour.close : '18:00';
        statusText = '$open-$close';
        dotColor = const Color(0xFF22C55E);
      }
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.access_time,
              color: Color(0xFF6B7280),
              size: 12,
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              const Text(
                'Today',
                style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
              ),
              const SizedBox(width: 6),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                statusText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Portfolio Card ────────────────────────────────────────────────────────
  Widget _buildPortfolioCard(ProfileController controller) {
    final items = controller.portfolioItems;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDE9FE), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: _gradientColors),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Portfolio',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              // ✅ View All → navigates to PortfolioScreen
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PortfolioScreen()),
                  );
                },
                child: const Row(
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9333EA),
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      color: Color(0xFF9333EA),
                      size: 14,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3E8FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.image_outlined,
                        color: Color(0xFFA855F7),
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No portfolio items yet',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Start building your portfolio',
                      style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PortfolioScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA855F7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Add Portfolio Items',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            const Text(
              'BEFORE / AFTER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B7280),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                itemBuilder: (context, idx) {
                  final item = items[idx];
                  final String? beforeUrl = item.beforeImage != null
                      ? (item.beforeImage!.startsWith('http')
                            ? item.beforeImage!
                            : 'https://beautyleap.onrender.com${item.beforeImage!}')
                      : null;
                  final String? afterUrl = item.afterImage != null
                      ? (item.afterImage!.startsWith('http')
                            ? item.afterImage!
                            : 'https://beautyleap.onrender.com${item.afterImage!}')
                      : null;
                  final String? singleUrl = item.singleImage != null
                      ? (item.singleImage!.startsWith('http')
                            ? item.singleImage!
                            : 'https://beautyleap.onrender.com${item.singleImage!}')
                      : null;

                  return Container(
                    width: 170,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            color: Colors.grey[200],
                            child: item.type == 'before-after'
                                ? Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          color: Colors.grey[200],
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              if (beforeUrl != null)
                                                Image.network(
                                                  beforeUrl,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      const Center(
                                                        child: Icon(
                                                          Icons.image,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                )
                                              else
                                                const Center(
                                                  child: Icon(
                                                    Icons.image,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              Positioned(
                                                top: 4,
                                                left: 4,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 4,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue
                                                        .withOpacity(0.85),
                                                    borderRadius:
                                                        BorderRadius.circular(3),
                                                  ),
                                                  child: const Text(
                                                    'Before',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(width: 1, color: Colors.white),
                                      Expanded(
                                        child: Container(
                                          color: Colors.grey[200],
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              if (afterUrl != null)
                                                Image.network(
                                                  afterUrl,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      const Center(
                                                        child: Icon(
                                                          Icons.image,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                )
                                              else
                                                const Center(
                                                  child: Icon(
                                                    Icons.image,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              Positioned(
                                                top: 4,
                                                right: 4,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 4,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green
                                                        .withOpacity(0.85),
                                                    borderRadius:
                                                        BorderRadius.circular(3),
                                                  ),
                                                  child: const Text(
                                                    'After',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Container(
                                    color: Colors.grey[200],
                                    width: double.infinity,
                                    height: double.infinity,
                                    child: singleUrl != null
                                        ? Image.network(
                                            singleUrl,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                            errorBuilder: (_, __, ___) =>
                                                const Center(
                                                  child: Icon(
                                                    Icons.image,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                          )
                                        : const Center(
                                            child: Icon(
                                              Icons.image,
                                              color: Colors.grey,
                                            ),
                                          ),
                                  ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          color: const Color(0xFF9333EA),
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                item.category,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 10,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Edit Profile Screen Navigation ───────────────────────────────────────
  Future<void> _openEditProfileScreen(ProfileController controller) async {
    final authUser = context.read<AuthController>().user;
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    Map<String, dynamic> merged = {};

    try {
      final data = await ApiService.getProfile();
      if (data is Map<String, dynamic>) {
        merged = Map<String, dynamic>.from(data);
      }
    } catch (_) {}

    merged['name'] ??= controller.profileModel?.name ?? authUser?.name;
    merged['email'] ??= controller.profileModel?.email ?? authUser?.email;
    merged['phone'] ??= controller.profileModel?.phone ?? authUser?.phone;
    merged['profileImage'] ??=
        controller.profileModel?.profileImage ?? authUser?.avatarUrl;
    merged['bannerImage'] ??= controller.profileModel?.bannerImage;
    merged['businessImage'] ??= controller.profileModel?.businessImage;

    if (!mounted) return;

    final updatedResult = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          apiBaseUrl: 'https://beautyleap.onrender.com',
          authToken: token,
          existingProfile: merged,
        ),
      ),
    );

    if (updatedResult != null && mounted) {
      if (updatedResult is Map<String, dynamic>) {
        controller.updateProfileFromMap(updatedResult);
      }
      context.read<WorkingHoursController>().fetchBusinessData();
    }
  }
}
