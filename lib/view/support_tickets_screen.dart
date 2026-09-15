import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controller/auth_controller.dart';
import '../controller/support_controller.dart';
import '../model/support_ticket_model.dart';
import 'support_ticket_detail_screen.dart';

class SupportTicketsScreen extends StatefulWidget {
  final bool? hideCreateButton;
  const SupportTicketsScreen({super.key, this.hideCreateButton});

  @override
  State<SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends State<SupportTicketsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupportController>().fetchTickets();
    });
  }

  void _showCreateTicketDialog(BuildContext context, SupportController controller) {
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'technical';
    String priority = 'medium';

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                width: 420,
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Create Support Ticket',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: subjectCtrl,
                        decoration: InputDecoration(
                          labelText: 'Subject',
                          hintText: 'e.g. Login access problem',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          hintText: 'Describe your issue in detail...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.all(14),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: category,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'technical', child: Text('Technical', overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'billing', child: Text('Billing', overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'feature_request', child: Text('Feature Request', overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'bug_report', child: Text('Bug Report', overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'other', child: Text('Other', overflow: TextOverflow.ellipsis)),
                              ],
                              onChanged: (val) {
                                if (val != null) setModalState(() => category = val);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: priority,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Priority',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'low', child: Text('Low', overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'medium', child: Text('Medium', overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'high', child: Text('High', overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'urgent', child: Text('Urgent', overflow: TextOverflow.ellipsis)),
                              ],
                              onChanged: (val) {
                                if (val != null) setModalState(() => priority = val);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(dialogCtx),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: controller.isCreating
                                ? null
                                : () async {
                                    if (subjectCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Please fill subject and description')),
                                      );
                                      return;
                                    }

                                    final ok = await controller.createTicket(
                                      subject: subjectCtrl.text.trim(),
                                      description: descCtrl.text.trim(),
                                      category: category,
                                      priority: priority,
                                    );

                                    if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                                    if (mounted) {
                                      ScaffoldMessenger.of(this.context).showSnackBar(
                                        SnackBar(
                                          content: Text(ok ? 'Ticket created successfully 🎉' : (controller.errorMessage ?? 'Failed to create ticket')),
                                          backgroundColor: ok ? const Color(0xFF10B981) : Colors.redAccent,
                                        ),
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9333EA),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: controller.isCreating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text('Create Ticket', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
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

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupportController>();
    final authController = context.watch<AuthController>();
    final isUserAdmin = authController.isAdmin || (authController.user?.role.toLowerCase() == 'admin');
    final hideCreateButton = widget.hideCreateButton ?? isUserAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9333EA),
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Support Management',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          if (!hideCreateButton)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton.icon(
                onPressed: () => _showCreateTicketDialog(context, controller),
                icon: const Icon(Icons.add, size: 16, color: Color(0xFF9333EA)),
                label: const Text('New Ticket', style: TextStyle(color: Color(0xFF9333EA), fontWeight: FontWeight.bold, fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchTickets(),
          color: const Color(0xFF9333EA),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filter Header Container (Matching Screenshot 1)
                _buildFilterHeader(controller),
                const SizedBox(height: 16),

                // Ticket List Container
                _buildTicketListContainer(controller),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterHeader(SupportController controller) {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 650;

          if (isNarrow) {
            return Column(
              children: [
                TextField(
                  controller: controller.searchController,
                  onChanged: (_) => controller.fetchTickets(),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                    prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildStatusDropdown(controller)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildCategoryDropdown(controller)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildPriorityDropdown(controller)),
                  ],
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: controller.searchController,
                  onChanged: (_) => controller.fetchTickets(),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: _buildStatusDropdown(controller)),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: _buildCategoryDropdown(controller)),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: _buildPriorityDropdown(controller)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusDropdown(SupportController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCBD5E1)),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedStatus,
          isExpanded: true,
          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
          items: const [
            DropdownMenuItem(value: 'All Status', child: Text('All Status')),
            DropdownMenuItem(value: 'open', child: Text('open')),
            DropdownMenuItem(value: 'in_progress', child: Text('in_progress')),
            DropdownMenuItem(value: 'resolved', child: Text('resolved')),
            DropdownMenuItem(value: 'closed', child: Text('closed')),
          ],
          onChanged: (val) {
            if (val != null) controller.setSelectedStatus(val);
          },
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(SupportController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCBD5E1)),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedCategory,
          isExpanded: true,
          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
          items: const [
            DropdownMenuItem(value: 'All Categories', child: Text('All Categories')),
            DropdownMenuItem(value: 'technical', child: Text('technical')),
            DropdownMenuItem(value: 'billing', child: Text('billing')),
            DropdownMenuItem(value: 'feature_request', child: Text('feature_request')),
            DropdownMenuItem(value: 'bug_report', child: Text('bug_report')),
            DropdownMenuItem(value: 'other', child: Text('other')),
          ],
          onChanged: (val) {
            if (val != null) controller.setSelectedCategory(val);
          },
        ),
      ),
    );
  }

  Widget _buildPriorityDropdown(SupportController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCBD5E1)),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedPriority,
          isExpanded: true,
          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
          items: const [
            DropdownMenuItem(value: 'All Priorities', child: Text('All Priorities')),
            DropdownMenuItem(value: 'low', child: Text('low')),
            DropdownMenuItem(value: 'medium', child: Text('medium')),
            DropdownMenuItem(value: 'high', child: Text('high')),
            DropdownMenuItem(value: 'urgent', child: Text('urgent')),
          ],
          onChanged: (val) {
            if (val != null) controller.setSelectedPriority(val);
          },
        ),
      ),
    );
  }

  Widget _buildTicketListContainer(SupportController controller) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator(color: Color(0xFF9333EA))),
            )
          else if (controller.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Column(
                  children: [
                    Text(controller.errorMessage!, style: const TextStyle(color: Colors.redAccent)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => controller.fetchTickets(),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9333EA)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.tickets.length,
              separatorBuilder: (_, __) => const Divider(height: 24, color: Color(0xFFE2E8F0)),
              itemBuilder: (context, index) {
                final ticket = controller.tickets[index];
                return _buildTicketRowItem(context, ticket, controller);
              },
            ),
            const SizedBox(height: 16),
            _buildPaginationFooter(controller),
          ],
        ],
      ),
    );
  }

  Widget _buildPaginationFooter(SupportController controller) {
    final total = controller.totalItems;
    if (total == 0) return const SizedBox.shrink();

    final start = (controller.currentPage - 1) * controller.itemsPerPage + 1;
    final end = (controller.currentPage * controller.itemsPerPage).clamp(0, total);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing $start-$end of $total',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
          Row(
            children: [
              OutlinedButton(
                onPressed: controller.currentPage > 1
                    ? () => controller.prevPage()
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(
                    color: controller.currentPage > 1 ? const Color(0xFF9333EA) : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  'Previous',
                  style: TextStyle(
                    fontSize: 12,
                    color: controller.currentPage > 1 ? const Color(0xFF9333EA) : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Page ${controller.currentPage} of ${controller.totalPages}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: controller.currentPage < controller.totalPages
                    ? () => controller.nextPage()
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(
                    color: controller.currentPage < controller.totalPages ? const Color(0xFF9333EA) : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 12,
                    color: controller.currentPage < controller.totalPages ? const Color(0xFF9333EA) : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget buildStatusBadge(String status) {
    switch (status.toLowerCase().trim()) {
      case 'open':
        return _statusBadge(
          'Open',
          Colors.blue,
        );

      case 'in_progress':
      case 'in-progress':
      case 'in progress':
        return _statusBadge(
          'In Progress',
          Colors.orange,
        );

      case 'resolved':
        return _statusBadge(
          'Resolved',
          Colors.green,
        );

      case 'closed':
        return _statusBadge(
          'Closed',
          Colors.grey,
        );

      default:
        return _statusBadge(
          status.isEmpty ? 'Unknown' : status,
          Colors.grey,
        );
    }
  }

  Widget buildPriorityBadge(String priority) {
    switch (priority.toLowerCase().trim()) {
      case 'low':
        return _statusBadge('Low', Colors.green);

      case 'medium':
        return _statusBadge('Medium', Colors.orange);

      case 'high':
        return _statusBadge('High', Colors.deepOrange);

      case 'urgent':
        return _statusBadge('Urgent', Colors.red);

      default:
        return _statusBadge(priority.isEmpty ? 'Normal' : priority, Colors.grey);
    }
  }

  Widget _buildTicketRowItem(BuildContext context, SupportTicket ticket, SupportController controller) {
    debugPrint(
      'UI BUILD => ${ticket.id} | '
      'status=${ticket.status} | '
      'priority=${ticket.priority}',
    );

    final dateFormatted = ticket.createdAt != null
        ? DateFormat('M/d/yyyy, h:mm:ss a').format(ticket.createdAt!.toLocal())
        : '';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: controller,
              child: SupportTicketDetailScreen(ticketId: ticket.id),
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.subject,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ticket.description,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              ticket.displayTicketId,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: ticket.displayTicketId));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Copied Ticket ID: ${ticket.displayTicketId}'),
                                    duration: const Duration(seconds: 2),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              child: const Icon(Icons.copy, size: 10, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        ticket.user.name.isNotEmpty ? ticket.user.name : 'User',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                      if (ticket.user.role.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            ticket.user.role,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF9333EA)),
                          ),
                        ),
                      if (ticket.business?.businessName.isNotEmpty == true)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            ticket.business!.businessName,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
                          ),
                        ),
                    ],
                  ),
                  if (dateFormatted.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      dateFormatted,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                buildStatusBadge(ticket.status),
                const SizedBox(height: 8),
                buildPriorityBadge(ticket.priority),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
