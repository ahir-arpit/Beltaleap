import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controller/support_team_controller.dart';
import '../model/support_team_model.dart';

import 'support_team_tickets_screen.dart';
import 'support_team_register_owner_screen.dart';
import 'support_team_referrals_screen.dart';
import 'support_team_profile_screen.dart';
import 'support_ticket_detail_screen.dart';
import '../widgets/support_team_bottom_navigation.dart';

class SupportTeamDashboardScreen extends StatefulWidget {
  const SupportTeamDashboardScreen({super.key});

  @override
  State<SupportTeamDashboardScreen> createState() =>
      _SupportTeamDashboardScreenState();
}

class _SupportTeamDashboardScreenState
    extends State<SupportTeamDashboardScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<SupportTeamController>();
      if (ctrl.stats == null && !ctrl.isLoading) {
        ctrl.fetchDashboard();
      }
    });
  }

  void _navigateToTab(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SupportTeamTicketsScreen(),
        ),
      ).then((_) {
        if (mounted) setState(() => _selectedTab = 0);
      });
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SupportTeamRegisterOwnerScreen(),
        ),
      ).then((_) {
        if (mounted) setState(() => _selectedTab = 0);
      });
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SupportTeamReferralsScreen(),
        ),
      ).then((_) {
        if (mounted) setState(() => _selectedTab = 0);
      });
    } else if (index == 4) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SupportTeamProfileScreen(),
        ),
      ).then((_) {
        if (mounted) setState(() => _selectedTab = 0);
      });
    } else {
      setState(() {
        _selectedTab = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      extendBody: true,
      bottomNavigationBar: SupportTeamBottomNav(
        selectedIndex: _selectedTab,
        onTap: _navigateToTab,
      ),
      body: SafeArea(
        bottom: false,
        child: Consumer<SupportTeamController>(
          builder: (context, controller, child) {
            if (controller.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            if (controller.error != null && controller.stats == null) {
              return Center(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Colors.redAccent,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        controller.error!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => controller.fetchDashboard(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7E22CE),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Retry',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              );
            }

            final stats = controller.stats;
            final tickets = controller.tickets;

            return RefreshIndicator(
              onRefresh: controller.refresh,
              color: const Color(0xFF7E22CE),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header Card
                    _buildHeaderCard(),
                    const SizedBox(height: 16),

                    // 2. Four Stat Cards Grid
                    _buildStatCardsRow(stats),
                    const SizedBox(height: 16),

                    // 3. Quick Actions Card
                    _buildQuickActionsCard(),
                    const SizedBox(height: 16),

                    // 4. Recent Tickets Card
                    _buildRecentTicketsCard(tickets),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── 1. HEADER CARD ──────────────────────────────────────────────
  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Support Team Dashboard',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Your Dashboard',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. FOUR STAT CARDS ROW ──────────────────────────────────────
  Widget _buildStatCardsRow(SupportTeamStats? stats) {
    final total = stats?.totalTickets ?? 0;
    final open = stats?.openTickets ?? 0;
    final inProgress = stats?.inProgressTickets ?? 0;
    final my = stats?.myTickets ?? 0;

    return Row(
      children: [
        Expanded(
          child: _buildSingleStatTile(
            label: 'Total',
            value: '$total',
            valueColor: const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSingleStatTile(
            label: 'Open',
            value: '$open',
            valueColor: const Color(0xFF2563EB),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSingleStatTile(
            label: 'In Progress',
            value: '$inProgress',
            valueColor: const Color(0xFFD97706),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSingleStatTile(
            label: 'My',
            value: '$my',
            valueColor: const Color(0xFF7E22CE),
          ),
        ),
      ],
    );
  }

  Widget _buildSingleStatTile({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. QUICK ACTIONS CARD ───────────────────────────────────────
  Widget _buildQuickActionsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  label: 'View All Tickets',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC084FC), Color(0xFFE879F9)],
                  ),
                  textColor: Colors.white,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SupportTeamTicketsScreen(),
                      ),
                    ).then((_) {
                      if (mounted) setState(() => _selectedTab = 0);
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  label: 'Open Tickets',
                  color: const Color(0xFFF0F9FF),
                  textColor: const Color(0xFF2563EB),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const SupportTeamTicketsScreen(initialStatus: 'open'),
                      ),
                    ).then((_) {
                      if (mounted) setState(() => _selectedTab = 0);
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  label: 'Register Owner',
                  color: const Color(0xFFF0FDF4),
                  textColor: const Color(0xFF16A34A),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const SupportTeamRegisterOwnerScreen(),
                      ),
                    ).then((_) {
                      if (mounted) setState(() => _selectedTab = 0);
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  label: 'My Referrals',
                  color: const Color(0xFFFFF7ED),
                  textColor: const Color(0xFFEA580C),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const SupportTeamReferralsScreen(),
                      ),
                    ).then((_) {
                      if (mounted) setState(() => _selectedTab = 0);
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    Color? color,
    Gradient? gradient,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  // ── 4. RECENT TICKETS CARD ──────────────────────────────────────
  Widget _buildRecentTicketsCard(List<SupportTicket> tickets) {
    final recent = tickets.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Tickets',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1F2937),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SupportTeamTicketsScreen(),
                    ),
                  );
                },
                child: Text(
                  'View All',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7E22CE),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No recent tickets found',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recent.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildTicketTile(recent[index]);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildTicketTile(SupportTicket ticket) {
    String formattedDate = '';
    if (ticket.createdAt != null) {
      formattedDate = DateFormat('dd MMM yyyy').format(ticket.createdAt!);
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SupportTicketDetailScreen(ticketId: ticket.id),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildPillBadge(
                  label: ticket.priority.toLowerCase(),
                  backgroundColor: _getPriorityBgColor(ticket.priority),
                  textColor: _getPriorityTextColor(ticket.priority),
                ),
                const SizedBox(width: 8),
                _buildPillBadge(
                  label: ticket.status.replaceAll('_', ' ').toLowerCase(),
                  backgroundColor: _getStatusBgColor(ticket.status),
                  textColor: _getStatusTextColor(ticket.status),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ticket.subject,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
            ),
            if (ticket.description.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                ticket.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    ticket.user.name.isNotEmpty ? ticket.user.name : 'Unknown User',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formattedDate,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPillBadge({
    required String label,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Color _getPriorityBgColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return const Color(0xFFFEE2E2);
      case 'high':
        return const Color(0xFFFEF3C7);
      case 'medium':
      case 'normal':
        return const Color(0xFFE0F2FE);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  Color _getPriorityTextColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return const Color(0xFFDC2626);
      case 'high':
        return const Color(0xFFD97706);
      case 'medium':
      case 'normal':
        return const Color(0xFF0284C7);
      default:
        return const Color(0xFF4B5563);
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase().replaceAll(' ', '_')) {
      case 'open':
        return const Color(0xFFDBEAFE);
      case 'in_progress':
        return const Color(0xFFFEF9C3);
      case 'resolved':
      case 'closed':
        return const Color(0xFFDCFCE7);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase().replaceAll(' ', '_')) {
      case 'open':
        return const Color(0xFF2563EB);
      case 'in_progress':
        return const Color(0xFFA16207);
      case 'resolved':
      case 'closed':
        return const Color(0xFF16A34A);
      default:
        return const Color(0xFF4B5563);
    }
  }
}
