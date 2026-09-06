import 'package:flutter/material.dart';
import '../model/admin_salon_model.dart';
import '../services/admin_salon_service.dart';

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
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                          _buildDetailRow(Icons.person_outline, 'Owner Name', salon.owner!.name),
                          const Divider(height: 16),
                          _buildDetailRow(Icons.email_outlined, 'Email', salon.owner!.email),
                          const Divider(height: 16),
                          _buildDetailRow(Icons.phone_outlined, 'Phone', salon.owner!.phone),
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
                          _buildDetailRow(Icons.phone, 'Business Phone', salon.phone!),
                          const Divider(height: 16),
                        ],
                        if (salon.email != null && salon.email!.isNotEmpty) ...[
                          _buildDetailRow(Icons.email, 'Business Email', salon.email!),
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

                  // 4. STATISTICS CARDS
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: salon.subscription != null &&
                                    salon.subscription!.status.toLowerCase() == 'active'
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            (salon.subscription?.status ?? 'INACTIVE').toUpperCase(),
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
}
