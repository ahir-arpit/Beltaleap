import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controller/support_controller.dart';
import '../model/support_ticket_model.dart';

class SupportTicketDetailScreen extends StatefulWidget {
  final String ticketId;

  const SupportTicketDetailScreen({super.key, required this.ticketId});

  @override
  State<SupportTicketDetailScreen> createState() => _SupportTicketDetailScreenState();
}

class _SupportTicketDetailScreenState extends State<SupportTicketDetailScreen> {
  final TextEditingController _responseCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupportController>().fetchTicketDetail(widget.ticketId);
    });
  }

  @override
  void dispose() {
    _responseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SupportController>();
    final ticket = controller.selectedTicket;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9333EA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ticket Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            tooltip: 'Delete Ticket',
            onPressed: ticket == null
                ? null
                : () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Ticket'),
                        content: const Text('Are you sure you want to delete this support ticket?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );

                    if (confirm == true && mounted) {
                      final ok = await controller.deleteTicket(ticket.id);
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok ? 'Support ticket deleted successfully' : 'Failed to delete ticket'),
                          ),
                        );
                      }
                    }
                  },
          ),
        ],
      ),
      body: SafeArea(
        child: controller.isLoading && ticket == null
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF9333EA)))
            : RefreshIndicator(
                color: const Color(0xFF9333EA),
                onRefresh: () async {
                  await controller.fetchTicketDetail(widget.ticketId);
                },
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (ticket != null) _buildTicketInfoCard(context, ticket, controller),
                            const SizedBox(height: 16),
                            if (ticket != null) _buildResponsesCard(ticket),
                          ],
                        ),
                      ),
                    ),
                    if (ticket != null) _buildReplyInputBox(context, ticket, controller),
                  ],
                ),
              ),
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

  Widget _buildTicketInfoCard(BuildContext context, SupportTicket ticket, SupportController controller) {
    debugPrint(
      'UI BUILD => ${ticket.id} | '
      'status=${ticket.status} | '
      'priority=${ticket.priority}',
    );

    final dateFormatted = ticket.createdAt != null
        ? DateFormat('M/d/yyyy, h:mm:ss a').format(ticket.createdAt!.toLocal())
        : '';
    final emailPart = ticket.user.email.isNotEmpty ? ' (${ticket.user.email})' : '';

    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.subject,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 6),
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
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ID: ${ticket.displayTicketId}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.copy, size: 12, color: Color(0xFF64748B)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              buildStatusBadge(ticket.status),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateFormatted,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              buildPriorityBadge(ticket.priority),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '${ticket.user.name}$emailPart',
                style: const TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w500),
              ),
              if (ticket.user.role.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    ticket.business!.businessName,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
                  ),
                ),
              if (ticket.assignedTo != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Assigned: ${ticket.assignedTo!.name}',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFD97706)),
                  ),
                ),
              if (ticket.resolvedAt != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Resolved: ${DateFormat('M/d/yy h:mm a').format(ticket.resolvedAt!.toLocal())}',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            ticket.description,
            style: const TextStyle(fontSize: 14, color: Color(0xFF334155), height: 1.4),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 14),

          // Update Status Options
          const Text(
            'Update Status',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 10),
          Row(
            children: ['open', 'in_progress', 'resolved', 'closed'].map((stOpt) {
              final currentNorm = ticket.status.toLowerCase().replaceAll(' ', '_');
              final isCurrent = currentNorm == stOpt;
              Color optColor;
              if (stOpt == 'resolved') {
                optColor = const Color(0xFF16A34A);
              } else if (stOpt == 'in_progress') {
                optColor = const Color(0xFFD97706);
              } else if (stOpt == 'open') {
                optColor = const Color(0xFF2563EB);
              } else {
                optColor = const Color(0xFF64748B);
              }

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => controller.updateTicketStatus(ticket.id, stOpt),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isCurrent ? optColor.withOpacity(0.15) : const Color(0xFFF1F5F9),
                      border: Border.all(color: isCurrent ? optColor : Colors.transparent),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      stOpt.replaceAll('_', ' '),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCurrent ? optColor : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsesCard(SupportTicket ticket) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          const Text(
            'Responses',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 14),
          if (ticket.responses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No responses yet. Support team will respond shortly.',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ticket.responses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final resp = ticket.responses[i];
                String senderName = 'Support Admin';
                if (resp.sender is TicketUser && (resp.sender as TicketUser).name.isNotEmpty) {
                  senderName = (resp.sender as TicketUser).name;
                } else if (resp.sender is Map && resp.sender['name'] != null) {
                  senderName = resp.sender['name'].toString();
                } else if (resp.senderRole.isNotEmpty) {
                  senderName = resp.senderRole.toUpperCase();
                }
                final timeFormatted = resp.createdAt != null
                    ? DateFormat('M/d/yyyy, h:mm:ss a').format(resp.createdAt!.toLocal())
                    : '';

                final roleLower = resp.senderRole.toLowerCase().trim();
                final customerName = ticket.user.name.toLowerCase().trim();
                final currentSenderName = senderName.toLowerCase().trim();

                final bool isMe = (roleLower == 'admin' ||
                        roleLower == 'support' ||
                        roleLower == 'superadmin' ||
                        currentSenderName.contains('admin') ||
                        currentSenderName.contains('you')) &&
                    (currentSenderName != customerName || customerName.isEmpty);

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isMe ? const Color(0xFFF3E8FF) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(14),
                          topRight: const Radius.circular(14),
                          bottomLeft: Radius.circular(isMe ? 14 : 2),
                          bottomRight: Radius.circular(isMe ? 2 : 14),
                        ),
                        border: Border.all(
                          color: isMe ? const Color(0xFFE9D5FF) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Text(
                                  isMe ? (senderName.toLowerCase() == 'admin' ? 'You (Admin)' : senderName) : senderName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: isMe ? const Color(0xFF6B21A8) : const Color(0xFF334155),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (timeFormatted.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  timeFormatted,
                                  style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            resp.message,
                            style: TextStyle(
                              fontSize: 13,
                              color: isMe ? const Color(0xFF3B0764) : const Color(0xFF0F172A),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildReplyInputBox(BuildContext context, SupportTicket ticket, SupportController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _responseCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Write your response...',
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
              contentPadding: const EdgeInsets.all(14),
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
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.isReplying
                  ? null
                  : () async {
                      final text = _responseCtrl.text.trim();
                      if (text.isEmpty) return;

                      final ok = await controller.sendResponse(ticket.id, text);
                      if (ok) {
                        _responseCtrl.clear();
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok ? 'Response sent successfully!' : 'Failed to send response'),
                            backgroundColor: ok ? const Color(0xFF10B981) : Colors.redAccent,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9333EA),
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: controller.isReplying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      'Send Response',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
