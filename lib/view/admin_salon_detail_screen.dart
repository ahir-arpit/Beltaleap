import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/admin_salon_model.dart';
import '../services/admin_salon_service.dart';
import '../utils/api_constants.dart';

class AdminSalonDetailScreen extends StatefulWidget {
  final String salonId;

  const AdminSalonDetailScreen({required this.salonId, super.key});

  @override
  State<AdminSalonDetailScreen> createState() => _AdminSalonDetailScreenState();
}

class _AdminSalonDetailScreenState extends State<AdminSalonDetailScreen> {
  final AdminSalonService _salonService = AdminSalonService();
  late Future<AdminSalonModel> _detailFuture;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() {
    setState(() {
      _detailFuture = _salonService.getSalonDetail(widget.salonId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9333EA), // Brand Purple Background
      appBar: AppBar(
        backgroundColor: const Color(0xFF9333EA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Salon Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadDetail,
            tooltip: 'Refresh Details',
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<AdminSalonModel>(
          future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.white70),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load salon details:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadDetail,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF9333EA),
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final salon = snapshot.data!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 0. TOP BANNER IMAGE (if available & valid)
                  _buildBannerImage(salon.businessImage),

                  // 1. SALON HEADER CARD
                  _buildCard(
                    child: Row(
                      children: [
                        _buildLargeAvatar(salon),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                salon.businessName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              if (salon.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  salon.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: salon.isActive
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  salon.isActive ? 'Active' : 'Inactive',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: salon.isActive
                                        ? const Color(0xFF16A34A)
                                        : Colors.redAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. OWNER INFORMATION CARD
                  if (salon.owner != null) ...[
                    _buildSectionHeader('Owner Information'),
                    _buildCard(
                      child: Column(
                        children: [
                          _buildDetailRow(
                            Icons.person_outline,
                            'Owner Name',
                            salon.owner!.name,
                          ),
                          const Divider(height: 16),
                          _buildDetailRow(
                            Icons.email_outlined,
                            'Email',
                            salon.owner!.email,
                          ),
                          const Divider(height: 16),
                          _buildDetailRow(
                            Icons.phone_outlined,
                            'Phone',
                            salon.owner!.phone,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // 3. CONTACT & ADDRESS CARD
                  _buildSectionHeader('Contact & Location'),
                  _buildCard(
                    child: Column(
                      children: [
                        if (salon.phone != null && salon.phone!.isNotEmpty) ...[
                          _buildDetailRow(
                            Icons.phone,
                            'Business Phone',
                            salon.phone!,
                          ),
                          const Divider(height: 16),
                        ],
                        if (salon.email != null && salon.email!.isNotEmpty) ...[
                          _buildDetailRow(
                            Icons.email,
                            'Business Email',
                            salon.email!,
                          ),
                          const Divider(height: 16),
                        ],
                        _buildDetailRow(
                          Icons.location_on_outlined,
                          'Address',
                          '${salon.address?.city ?? 'N/A'}${salon.address?.state != null && salon.address!.state.isNotEmpty ? ', ${salon.address!.state}' : ''}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. BUSINESS HOURS CARD
                  _buildBusinessHoursCard(salon.businessHours),

                  // 5. SOCIAL MEDIA CARD (only if links exist)
                  _buildSocialMediaCard(salon.socialLinks),

                  // 6. STATISTICS CARDS
                  if (salon.stats != null) ...[
                    _buildSectionHeader('Statistics'),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMiniStat(
                            'Bookings',
                            '${salon.stats!.totalBookings}',
                            Icons.calendar_today_outlined,
                            const Color(0xFF9333EA),
                            const Color(0xFFF3E8FF),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildMiniStat(
                            'Clients',
                            '${salon.stats!.totalClients}',
                            Icons.people_outline,
                            const Color(0xFF16A34A),
                            const Color(0xFFDCFCE7),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildMiniStat(
                            'Revenue',
                            '₹${salon.stats!.totalRevenue}',
                            Icons.currency_rupee_outlined,
                            const Color(0xFF0284C7),
                            const Color(0xFFE0F2FE),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],

                  // 5. SUBSCRIPTION INFORMATION CARD
                  _buildSectionHeader('Subscription Information'),
                  _buildCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              salon.subscription?.plan ?? 'None',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Status: ${salon.subscription?.status ?? 'not subscribed'}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: salon.subscription != null &&
                                        salon.subscription!.status.toLowerCase() == 'active'
                                    ? const Color(0xFFDCFCE7)
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                (salon.subscription?.status ?? 'INACTIVE').toLowerCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: salon.subscription != null &&
                                          salon.subscription!.status.toLowerCase() == 'active'
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                            if (salon.subscription?.endDate != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Ends: ${DateFormat('M/d/yyyy').format(salon.subscription!.endDate!.toLocal())}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 6. RECENT BOOKINGS TABLE
                  if (salon.recentBookings.isNotEmpty) ...[
                    _buildSectionHeader('Recent Bookings'),
                    _buildCard(
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: salon.recentBookings.length,
                        separatorBuilder: (_, __) => const Divider(height: 16),
                        itemBuilder: (context, index) {
                          final booking = salon.recentBookings[index];
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking.serviceName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${booking.clientName} • ${booking.date}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '₹${booking.amount}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    booking.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: booking.status.toLowerCase() == 'completed'
                                          ? const Color(0xFF16A34A)
                                          : Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Section Header Text
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  // White Card Container
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  // Detail Row Helper
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF64748B)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 2),
            Text(
              value.isNotEmpty ? value : 'N/A',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Mini Stat Card Helper
  Widget _buildMiniStat(
    String label,
    String value,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  // Large Avatar Component
  Widget _buildLargeAvatar(AdminSalonModel salon) {
    final img = salon.businessImage;
    if (img != null && img.isNotEmpty && (img.startsWith('http') || img.startsWith('/'))) {
      final fullUrl = img.startsWith('http') ? img : 'https://beautyleap.onrender.com$img';
      return CircleAvatar(
        radius: 28,
        backgroundImage: NetworkImage(fullUrl),
        backgroundColor: const Color(0xFFF3E8FF),
      );
    }

    final initials = salon.businessName.trim().isNotEmpty
        ? salon.businessName
            .trim()
            .split(' ')
            .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
            .take(2)
            .join()
        : 'S';

    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        color: Color(0xFFF3E8FF),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF9333EA),
          ),
        ),
      ),
    );
  }

  // Banner Image Component (0px height on error/missing frame so no purple gap)
  Widget _buildBannerImage(String? imagePath) {
    if (imagePath == null || imagePath.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final url = ApiConstants.imageUrl(imagePath);
    if (url.isEmpty) return const SizedBox.shrink();

    return Image.network(
      url,
      width: double.infinity,
      height: 160,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return Container(
            width: double.infinity,
            height: 160,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: child,
            ),
          );
        }
        return const SizedBox.shrink();
      },
      errorBuilder: (context, error, stackTrace) {
        return const SizedBox.shrink();
      },
    );
  }

  // Business Hours Card Component
  Widget _buildBusinessHoursCard(Map<String, dynamic>? businessHours) {
    if (businessHours == null || businessHours.isEmpty) {
      return const SizedBox.shrink();
    }

    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    bool hasAnyHours = false;
    for (final day in days) {
      final hours = businessHours[day.toLowerCase()] ?? businessHours[day];
      if (hours != null) {
        hasAnyHours = true;
        break;
      }
    }
    if (!hasAnyHours) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Business Hours'),
        _buildCard(
          child: Column(
            children: days.map((day) {
              final hours =
                  businessHours[day.toLowerCase()] ?? businessHours[day];
              String hoursText = 'Closed';
              if (hours != null) {
                if (hours is Map) {
                  final open = hours['open'] ?? hours['from'] ?? '09:00';
                  final close = hours['close'] ?? hours['to'] ?? '18:00';
                  final isOpen = hours['isOpen'] ?? hours['open'] ?? true;
                  if (isOpen == false || isOpen == 'false') {
                    hoursText = 'Closed';
                  } else {
                    hoursText = '$open - $close';
                  }
                } else if (hours is String && hours.isNotEmpty) {
                  hoursText = hours;
                }
              }

              final isClosed = hoursText.toLowerCase() == 'closed';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      day,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      hoursText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isClosed
                            ? Colors.redAccent
                            : const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  // Social Media Check Helper
  bool _hasSocialLinks(Map<String, dynamic>? socialLinks) {
    if (socialLinks == null || socialLinks.isEmpty) return false;
    for (final value in socialLinks.values) {
      if (value != null &&
          value.toString().trim().isNotEmpty &&
          value.toString().trim() != 'N/A') {
        return true;
      }
    }
    return false;
  }

  // Social Media Card (Only shown IF social links exist and are non-empty)
  Widget _buildSocialMediaCard(Map<String, dynamic>? socialLinks) {
    if (!_hasSocialLinks(socialLinks)) return const SizedBox.shrink();

    final validEntries = socialLinks!.entries.where((e) {
      final val = e.value?.toString().trim();
      return val != null && val.isNotEmpty && val != 'N/A';
    }).toList();

    if (validEntries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Social Media'),
        _buildCard(
          child: Column(
            children: validEntries.asMap().entries.map((entry) {
              final idx = entry.key;
              final e = entry.value;
              final keyName = e.key;
              final val = e.value.toString();
              final platform = keyName.toUpperCase();

              IconData iconData = Icons.link;
              if (platform.contains('INSTAGRAM')) {
                iconData = Icons.camera_alt_outlined;
              } else if (platform.contains('FACEBOOK')) {
                iconData = Icons.facebook_outlined;
              } else if (platform.contains('TWITTER') || platform.contains('X')) {
                iconData = Icons.alternate_email;
              } else if (platform.contains('YOUTUBE')) {
                iconData = Icons.play_circle_outline;
              } else if (platform.contains('WEBSITE')) {
                iconData = Icons.language_outlined;
              }

              return Column(
                children: [
                  if (idx > 0) const Divider(height: 16),
                  _buildDetailRow(iconData, keyName, val),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}
