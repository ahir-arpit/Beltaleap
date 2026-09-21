import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controller/auth_controller.dart';
import '../controller/support_team_controller.dart';
import '../model/support_team_model.dart';
import 'support_team_register_owner_screen.dart';
import 'support_team_referrals_screen.dart';
import 'support_team_profile_screen.dart';
import '../widgets/support_team_bottom_navigation.dart';

class SupportTeamTicketsScreen extends StatefulWidget {
  final String? initialStatus;

  const SupportTeamTicketsScreen({this.initialStatus, super.key});

  @override
  State<SupportTeamTicketsScreen> createState() =>
      _SupportTeamTicketsScreenState();
}

class _SupportTeamTicketsScreenState extends State<SupportTeamTicketsScreen> {
  final int _selectedTab = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<SupportTeamController>();
      if (widget.initialStatus != null && widget.initialStatus!.isNotEmpty) {
        ctrl.setStatusFilter(widget.initialStatus!);
      } else if (ctrl.stats == null && !ctrl.isLoading) {
        ctrl.fetchDashboard();
      }
    });
  }

  void _navigateToTab(int index) {
    if (index == 0) {
      Navigator.popUntil(context, (route) => route.isFirst);
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const SupportTeamRegisterOwnerScreen(),
        ),
      );
    } else if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SupportTeamReferralsScreen()),
      );
    } else if (index == 4) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SupportTeamProfileScreen()),
      );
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

            if (controller.error != null && controller.tickets.isEmpty) {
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
                        child: const Text(
                          'Retry',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final stats = controller.stats;
            final tickets = controller.filteredTickets;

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

                    // 2. Stat Cards Row
                    _buildStatCardsRow(stats),
                    const SizedBox(height: 16),

                    // 3. Dropdown Filters
                    _buildDropdownFiltersCard(controller),
                    const SizedBox(height: 16),

                    // 4. Tickets List
                    if (tickets.isEmpty)
                      _buildEmptyCard()
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: tickets.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          return _buildTicketDetailCard(
                            tickets[index],
                            controller,
                          );
                        },
                      ),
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
            'Support Tickets',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Customer queries',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. STAT CARDS ROW ────────────────────────────────────────────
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

  // ── 3. DROPDOWN FILTERS CARD ────────────────────────────────────
  Widget _buildDropdownFiltersCard(SupportTeamController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
      child: Row(
        children: [
          // Status Filter Dropdown
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.statusFilter,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All Status')),
                    DropdownMenuItem(value: 'open', child: Text('Open')),
                    DropdownMenuItem(
                      value: 'in_progress',
                      child: Text('In Progress'),
                    ),
                    DropdownMenuItem(
                      value: 'resolved',
                      child: Text('Resolved'),
                    ),
                    DropdownMenuItem(value: 'closed', child: Text('Closed')),
                  ],
                  onChanged: (val) {
                    if (val != null) controller.setStatusFilter(val);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Priority Filter Dropdown
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.priorityFilter,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All Priority')),
                    DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                    DropdownMenuItem(value: 'high', child: Text('High')),
                    DropdownMenuItem(value: 'normal', child: Text('Normal')),
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                  ],
                  onChanged: (val) {
                    if (val != null) controller.setPriorityFilter(val);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. TICKET DETAIL CARD ───────────────────────────────────────
  Widget _buildTicketDetailCard(
    SupportTicket ticket,
    SupportTeamController controller,
  ) {
    String formattedDateTime = '';
    if (ticket.createdAt != null) {
      formattedDateTime = DateFormat(
        'dd MMM yyyy, hh:mm a',
      ).format(ticket.createdAt!);
    }

    final authUser = context.watch<AuthController>().user;
    final currentUserId = authUser?.id ?? '';

    final assignedId = ticket.assignedTo?.id ?? ticket.lockedBy;
    final isAssigned = (ticket.assignedTo != null) ||
        (ticket.lockedBy != null && ticket.lockedBy!.isNotEmpty);
    final isAssignedToMe = isAssigned &&
        currentUserId.isNotEmpty &&
        assignedId == currentUserId;
    final isAssignedToOther = isAssigned && !isAssignedToMe;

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
          // Badges Row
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
          const SizedBox(height: 12),

          // Subject
          Text(
            ticket.subject,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),

          // Description
          if (ticket.description.isNotEmpty)
            Text(
              ticket.description,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF6B7280),
              ),
            ),
          const SizedBox(height: 14),

          // User info & Date Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.user.name.isNotEmpty
                          ? ticket.user.name
                          : 'Unknown User',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4B5563),
                      ),
                    ),
                    if (ticket.user.email.isNotEmpty)
                      Text(
                        ticket.user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF9CA3AF),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formattedDateTime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                    if (ticket.assignedToName != null &&
                        ticket.assignedToName!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Assigned: ${ticket.assignedToName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF9333EA),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Action Controls Row (Lock & Start vs [Unlock, Details, Status Dropdown] vs Locked by another)
          if (isAssignedToOther)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'Locked by another',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            )
          else if (isAssignedToMe)
            Row(
              children: [
                // 1. Unlock Button
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final success = await controller.unlockTicket(ticket.id);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? 'Ticket unlocked' : 'Failed to unlock ticket',
                            ),
                            backgroundColor: success ? const Color(0xFF16A34A) : Colors.redAccent,
                          ),
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Unlock',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD97706),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 2. Details Button
                Expanded(
                  child: InkWell(
                    onTap: () {
                      _showTicketDetailsModal(context, ticket, controller);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Details',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 3. Status Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _getValidStatusValue(ticket.status),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF475569)),
                      isDense: true,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E293B),
                      ),
                      onChanged: (String? newStatus) async {
                        if (newStatus != null) {
                          await controller.updateStatus(ticket.id, newStatus);
                        }
                      },
                      items: const [
                        DropdownMenuItem(value: 'open', child: Text('Open')),
                        DropdownMenuItem(value: 'in_progress', child: Text('In Progress')),
                        DropdownMenuItem(value: 'resolved', child: Text('Resolved')),
                        DropdownMenuItem(value: 'closed', child: Text('Closed')),
                      ],
                    ),
                  ),
                ),
              ],
            )
          else
            InkWell(
              onTap: () async {
                final success = await controller.lockTicket(ticket.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Ticket locked and started'
                            : 'Failed to lock ticket',
                      ),
                      backgroundColor: success
                          ? const Color(0xFF16A34A)
                          : Colors.redAccent,
                    ),
                  );
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE040FB), Color(0xFFD946EF)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD946EF).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  'Lock & Start',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getValidStatusValue(String raw) {
    final s = raw.toLowerCase().replaceAll(' ', '_');
    if (s == 'open' || s == 'in_progress' || s == 'resolved' || s == 'closed') {
      return s;
    }
    return 'in_progress';
  }

  void _showTicketDetailsModal(
    BuildContext context,
    SupportTicket initialTicket,
    SupportTeamController controller,
  ) {
    final responseController = TextEditingController();
    bool isSending = false;
    bool isLoadingDetail = true;
    SupportTicket currentTicket = initialTicket;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            // Fetch fresh ticket detail with responses on open
            if (isLoadingDetail) {
              controller.fetchTicketDetail(initialTicket.id).then((fresh) {
                if (dialogCtx.mounted && fresh != null) {
                  setModalState(() {
                    currentTicket = fresh;
                    isLoadingDetail = false;
                  });
                } else if (dialogCtx.mounted) {
                  setModalState(() {
                    isLoadingDetail = false;
                  });
                }
              });
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: Colors.white,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 450),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Title & Close Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ticket Details',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            icon: const Icon(Icons.close, size: 20, color: Color(0xFF6B7280)),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Subject
                      Text(
                        'Subject',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF9CA3AF),
                        ),
                      ),
                      Text(
                        currentTicket.subject,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Description
                      if (currentTicket.description.isNotEmpty) ...[
                        Text(
                          'Description',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        Text(
                          currentTicket.description,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Priority & Status Badges
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Priority',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 4),
                              _buildPillBadge(
                                label: currentTicket.priority.toLowerCase(),
                                backgroundColor: _getPriorityBgColor(currentTicket.priority),
                                textColor: _getPriorityTextColor(currentTicket.priority),
                              ),
                            ],
                          ),
                          const SizedBox(width: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 4),
                              _buildPillBadge(
                                label: currentTicket.status.replaceAll('_', ' ').toLowerCase(),
                                backgroundColor: _getStatusBgColor(currentTicket.status),
                                textColor: _getStatusTextColor(currentTicket.status),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Customer
                      Text(
                        'Customer',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF9CA3AF),
                        ),
                      ),
                      Text(
                        currentTicket.user.name.isNotEmpty ? currentTicket.user.name : 'Unknown User',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                      if (currentTicket.user.email.isNotEmpty)
                        Text(
                          currentTicket.user.email,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      const SizedBox(height: 14),

                      // Responses Header
                      Text(
                        'Responses',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Responses List
                      if (isLoadingDetail)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF7E22CE),
                              ),
                            ),
                          ),
                        )
                      else if (currentTicket.responses.isEmpty)
                        Text(
                          'No responses yet',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF6B7280),
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: currentTicket.responses.map((resp) {
                            String formattedDate = '';
                            if (resp.createdAt != null) {
                              formattedDate = DateFormat('dd MMM yyyy, hh:mm a')
                                  .format(resp.createdAt!.toLocal());
                            }
                            final senderText = resp.senderName.isNotEmpty
                                ? resp.senderName
                                : (resp.senderRole.isNotEmpty ? resp.senderRole : 'Support');

                            final roleLower = resp.senderRole.toLowerCase().trim();
                            final customerName = currentTicket.user.name.toLowerCase().trim();
                            final currentSenderName = senderText.toLowerCase().trim();

                            final bool isMe = (roleLower == 'admin' ||
                                    roleLower == 'support' ||
                                    roleLower == 'superadmin' ||
                                    currentSenderName.contains('support') ||
                                    currentSenderName.contains('you')) &&
                                (currentSenderName != customerName || customerName.isEmpty);

                            return Align(
                              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isMe ? const Color(0xFFF3E8FF) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(12),
                                    topRight: const Radius.circular(12),
                                    bottomLeft: Radius.circular(isMe ? 12 : 2),
                                    bottomRight: Radius.circular(isMe ? 2 : 12),
                                  ),
                                  border: Border.all(
                                    color: isMe ? const Color(0xFFE9D5FF) : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      resp.message,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: isMe ? const Color(0xFF3B0764) : const Color(0xFF1F2937),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formattedDate.isNotEmpty
                                          ? '$senderText • $formattedDate'
                                          : senderText,
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: isMe ? const Color(0xFF7E22CE) : const Color(0xFF9CA3AF),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 16),

                      // Response TextField
                      TextField(
                        controller: responseController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Write your response...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF9CA3AF),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Send Response Button
                      InkWell(
                        onTap: isSending
                            ? null
                            : () async {
                                final text = responseController.text.trim();
                                if (text.isEmpty) return;

                                setModalState(() {
                                  isSending = true;
                                });

                                final updated = await controller.sendResponse(
                                  currentTicket.id,
                                  text,
                                );

                                if (dialogCtx.mounted) {
                                  setModalState(() {
                                    if (updated != null) {
                                      currentTicket = updated;
                                    }
                                    responseController.clear();
                                    isSending = false;
                                  });

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        updated != null
                                            ? 'Response sent'
                                            : 'Failed to send response',
                                      ),
                                      backgroundColor: updated != null
                                          ? const Color(0xFF16A34A)
                                          : Colors.redAccent,
                                    ),
                                  );
                                }
                              },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE040FB), Color(0xFFD946EF)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: isSending
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Send Response',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            color: Colors.grey.shade400,
            size: 56,
          ),
          const SizedBox(height: 12),
          Text(
            'No tickets found',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'There are currently no tickets matching your search criteria.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
        ],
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
