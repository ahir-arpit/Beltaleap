import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/client_infocontroller.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/services/api_client.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/utils/api_constants.dart';
import 'package:salon_app/view/add_client.dart';
import 'package:salon_app/view/booking_view.dart';
import 'package:salon_app/view/client_billings_screen.dart';
import 'package:salon_app/view/create_invoice.dart';
import 'package:salon_app/view/schedule_booking_view.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';


class ClientInfoScreen extends StatefulWidget {
  final String clientId;

  const ClientInfoScreen({super.key, required this.clientId});

  @override
  State<ClientInfoScreen> createState() => _ClientInfoScreenState();
}

class _ClientInfoScreenState extends State<ClientInfoScreen> {
  late ClientInfoController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ClientInfoController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadClient(widget.clientId);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _makeCall(String phone) async {
    if (phone.trim().isEmpty) return;
    final uri = Uri.parse('tel:${phone.trim()}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendMessage(String phone) async {
    if (phone.trim().isEmpty) return;
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final waUri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } else {
      final smsUri = Uri.parse('sms:${phone.trim()}');
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      }
    }
  }

  Future<void> _confirmDeleteClient(String clientId) async {
    final user = context.read<AuthController>().user;
    if (user != null) {
      final allowed = checkPermission(
        context: context,
        user: user,
        permission: AppPermissions.canDeleteClient,
        deniedMessage: 'You do not have permission to delete clients',
        disabledMessage: 'Deleting clients has been disabled',
      );
      if (!allowed) return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Client'),
        content: const Text('Are you sure you want to delete this client?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await ApiService.deleteClient(clientId);
        if (mounted) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete client: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Consumer<ClientInfoController>(
        builder: (context, ctrl, _) {
          return Scaffold(
            backgroundColor: const Color(0xFFB57BEE),
            body: ctrl.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white))
                : ctrl.error != null
                    ? _buildError(ctrl)
                    : ctrl.client == null
                        ? const SizedBox()
                        : _buildBody(ctrl),
          );
        },
      ),
    );
  }

  // ── Error ─────────────────────────────────────────────────
  Widget _buildError(ClientInfoController ctrl) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 48),
          const SizedBox(height: 12),
          Text(ctrl.error!, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ctrl.refresh(widget.clientId),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────
  Widget _buildBody(ClientInfoController ctrl) {
    final client = ctrl.client!;
    final now = DateTime.now();
    final isBirthdayToday = client.birthday != null &&
        client.birthday!.month == now.month &&
        client.birthday!.day == now.day;
    final isAnniversaryToday = client.anniversary != null &&
        client.anniversary!.month == now.month &&
        client.anniversary!.day == now.day;

    return Column(
      children: [
        _buildHeader(client, ctrl),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (isBirthdayToday) ...[
                  _buildCelebrationBanner(client, isBirthday: true),
                  const SizedBox(height: 8),
                ],
                if (isAnniversaryToday) ...[
                  _buildCelebrationBanner(client, isBirthday: false),
                  const SizedBox(height: 8),
                ],
                _buildAppointmentsCard(ctrl),
                const SizedBox(height: 8),
                _buildBillingCard(ctrl),
                const SizedBox(height: 8),
                _buildDetailsCard(client),
                const SizedBox(height: 8),
                _buildReferralCard(client),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        _buildBottomButtons(ctrl),
      ],
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader(ClientModel client, ClientInfoController ctrl) {
    return Container(
      color: const Color(0xFF9B3FD4),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Back + Edit + Delete
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.chevron_left,
                          color: Colors.white),
                    ),
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          final user = context.read<AuthController>().user;
                          if (user != null) {
                            final allowed = checkPermission(
                              context: context,
                              user: user,
                              permission: AppPermissions.canEditClient,
                              deniedMessage: 'You do not have permission to edit clients',
                              disabledMessage: 'Editing clients has been disabled',
                            );
                            if (!allowed) return;
                          }
                          final updated = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddClientScreen(client: client),
                            ),
                          );
                          if (updated == true && mounted) {
                            _controller.loadClient(widget.clientId);
                          }
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.edit_outlined,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _confirmDeleteClient(client.id),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.delete_outline,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Avatar + Name + Badge + Phone + Email
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.purple.shade300,
                    child: Text(
                      client.initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                client.name.isEmpty ? 'Client' : client.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: client.statusColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                client.displayStatus,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (client.birthday != null &&
                                client.birthday!.month == DateTime.now().month &&
                                client.birthday!.day == DateTime.now().day) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEC4899),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.cake, color: Colors.white, size: 10),
                                    SizedBox(width: 3),
                                    Text(
                                      'Birthday',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (client.anniversary != null &&
                                client.anniversary!.month == DateTime.now().month &&
                                client.anniversary!.day == DateTime.now().day) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF43F5E),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.favorite, color: Colors.white, size: 10),
                                    SizedBox(width: 3),
                                    Text(
                                      'Anniversary',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (client.phone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            client.phone,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 13,
                            ),
                          ),
                        ],
                        if (client.email.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            client.email,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Call + Message buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _makeCall(client.phone),
                      icon: const Icon(Icons.phone_outlined,
                          size: 14, color: Colors.white),
                      label: const Text('Call',
                          style: TextStyle(
                              color: Colors.white, fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        side: BorderSide(
                            color: Colors.white.withOpacity(0.4)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _sendMessage(client.phone),
                      icon: const Icon(Icons.message_outlined,
                          size: 14, color: Colors.white),
                      label: const Text('Message',
                          style: TextStyle(
                              color: Colors.white, fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        side: BorderSide(
                            color: Colors.white.withOpacity(0.4)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(
                color: Colors.white.withOpacity(0.2),
                height: 1,
                thickness: 0.8,
              ),
              const SizedBox(height: 12),

              // Visits | Paid | Due | Referrals
              Row(
                children: [
                  _statItem('${client.totalVisits}', 'Visits'),
                  _statItem(
                    '₹${ctrl.totalPaid.toStringAsFixed(0)}',
                    'Paid',
                    valueColor: const Color(0xFF22C55E),
                  ),
                  _statItem(
                    '₹${ctrl.totalDue.toStringAsFixed(0)}',
                    'Due',
                    valueColor: const Color(0xFFF97316),
                  ),
                  _statItem('${client.referrals}', 'Referrals'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String value, String label,
      {Color valueColor = Colors.white}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ── Appointments card ─────────────────────────────────────
  Widget _buildAppointmentsCard(ClientInfoController ctrl) {
    return _card(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _iconBox(Icons.calendar_today_outlined,
                      Colors.purple.shade100, Colors.purple),
                  const SizedBox(width: 8),
                  const Text('Appointments',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              GestureDetector(
                onTap: () {
                  final user = context.read<AuthController>().user;
                  if (user != null) {
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canUseCalendarAI,
                      adminControl: AdminControls.calendarAI,
                      deniedMessage:
                          'You do not have permission to access Calendar',
                      disabledMessage: 'Calendar features have been disabled',
                    );
                    if (!allowed) return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BookingView(initialSelectedIndex: 0),
                    ),
                  );
                },
                child: const Text('+ Book',
                    style: TextStyle(
                        color: Colors.purple,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (ctrl.isAppointmentsLoading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (ctrl.appointments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No appointments yet',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            )
          else ...[
            ...ctrl.appointments.map((appt) => _appointmentItem(appt)),
            const SizedBox(height: 12),
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingView(
                        initialSelectedIndex: 0,
                        filterClientId: widget.clientId,
                        filterClientName: ctrl.client?.name,
                      ),
                    ),
                  );
                },
                child: Text(
                  'View All Appointments (${ctrl.appointments.length}) >',
                  style: const TextStyle(
                    color: Colors.purple,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _appointmentItem(Map<String, dynamic> appt) {
    // Safely read fields from raw JSON
    String serviceName = 'Service';
    if (appt['serviceName'] != null && appt['serviceName'].toString().isNotEmpty) {
      serviceName = appt['serviceName'].toString();
    } else if (appt['service'] is Map && appt['service']['name'] != null) {
      serviceName = appt['service']['name'].toString();
    } else if (appt['service'] is String && appt['service'].toString().isNotEmpty) {
      serviceName = appt['service'].toString();
    } else if (appt['services'] is List && appt['services'].isNotEmpty) {
      final s = appt['services'][0];
      if (s is Map && s['name'] != null) {
        serviceName = s['name'].toString();
      } else if (s is String) {
        serviceName = s;
      }
    } else if (appt['serviceId'] is Map && appt['serviceId']['name'] != null) {
      serviceName = appt['serviceId']['name'].toString();
    } else if (appt['title'] != null && appt['title'].toString().isNotEmpty) {
      serviceName = appt['title'].toString();
    }

    String rawStatus = appt['status']?.toString() ?? 'Upcoming';
    String status = rawStatus;
    if (rawStatus.toLowerCase() == 'scheduled' || rawStatus.toLowerCase() == 'upcoming') {
      status = 'Upcoming';
    } else if (rawStatus.isNotEmpty) {
      status = rawStatus[0].toUpperCase() + rawStatus.substring(1);
    }

    String dateLabel = '';
    final rawDate = appt['date'] ?? appt['bookingDate'] ?? appt['createdAt'];
    if (rawDate != null) {
      final dt = DateTime.tryParse(rawDate.toString());
      if (dt != null) {
        const months = [
          '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        final yearStr = dt.year.toString();
        final yearShort = yearStr.length >= 4 ? yearStr.substring(2) : yearStr;
        dateLabel = '${months[dt.month]} ${dt.day}, $yearShort';
      }
    }

    final timeLabel = (appt['time'] ?? appt['startTime'] ?? appt['slot'])?.toString() ?? '';
    if (timeLabel.isNotEmpty) {
      dateLabel = dateLabel.isNotEmpty ? '$dateLabel • $timeLabel' : timeLabel;
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(serviceName,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                if (dateLabel.isNotEmpty)
                  Text(dateLabel,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFA855F7), // Purple pill matching web
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  status,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.sync, size: 11, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Billing card ──────────────────────────────────────────
  Widget _buildBillingCard(ClientInfoController ctrl) {
    return _card(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _iconBox(Icons.receipt_outlined,
                      Colors.green.shade100, Colors.green),
                  const SizedBox(width: 8),
                  const Text('Billing',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              GestureDetector(
                onTap: () async {
                  final user = context.read<AuthController>().user;
                  if (user != null) {
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canBillClient,
                      adminControl: AdminControls.canCreateInvoice,
                      deniedMessage: 'You do not have permission to bill clients',
                      disabledMessage: 'Billing feature has been disabled',
                    );
                    if (!allowed) return;
                  }
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateInvoiceView(client: ctrl.client),
                    ),
                  );
                  if (context.mounted) {
                    ctrl.loadInvoices(widget.clientId);
                  }
                },
                child: const Text('+ Bill',
                    style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (ctrl.isBillsLoading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (ctrl.invoices.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No bills yet',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            )
          else ...[
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: ctrl.invoices.length > 3 ? 210 : double.infinity,
              ),
              child: SingleChildScrollView(
                physics: ctrl.invoices.length > 3
                    ? const BouncingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                child: Column(
                  children: ctrl.invoices.map((inv) => _invoiceItem(inv)).toList(),
                ),
              ),
            ),
            if (ctrl.invoices.isNotEmpty) ...[
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  onTap: () {
                    if (ctrl.client != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClientBillingsScreen(client: ctrl.client!),
                        ),
                      );
                    }
                  },
                  child: Text(
                    'View All Billings (${ctrl.invoices.length}) >',
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _invoiceItem(Map<String, dynamic> inv) {
    String invNum = inv['invoiceNumber']?.toString() ??
        inv['invoice_number']?.toString() ??
        (inv['_id'] != null ? '#${inv['_id'].toString().substring(0, 6)}' : '#INV');

    if (!invNum.startsWith('#')) {
      invNum = '#$invNum';
    }

    String dateStr = '';
    final rawDate = inv['date'] ?? inv['createdAt'];
    if (rawDate != null) {
      final dt = DateTime.tryParse(rawDate.toString());
      if (dt != null) {
        const months = [
          '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        dateStr = '${months[dt.month]} ${dt.day}, ${dt.year}';
      } else {
        dateStr = rawDate.toString().split('T')[0];
      }
    }

    final total = double.tryParse((inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0).toString()) ?? 0.0;
    final amountPaid = double.tryParse((inv['amountPaid'] ?? inv['paidAmount'] ?? 0).toString()) ?? 0.0;
    final due = double.tryParse((inv['due'] ?? inv['remainingAmount'] ?? (total - amountPaid)).toString()) ?? (total - amountPaid);
    final rawStatus = (inv['paymentStatus'] ?? inv['status'] ?? 'Pending').toString();
    final statusLower = rawStatus.toLowerCase();
    final isPaid = statusLower == 'paid';
    final isPartial = statusLower == 'partial';
    final status = isPaid ? 'Paid' : (isPartial ? 'Partial' : (rawStatus.isNotEmpty ? rawStatus[0].toUpperCase() + rawStatus.substring(1) : 'Pending'));

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invNum,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  if (dateStr.isNotEmpty)
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isPaid
                              ? const Color(0xFF10B981)
                              : (isPartial ? const Color(0xFFD97706) : Colors.red),
                        ),
                      ),
                    ],
                  ),
                  if (isPaid) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.sync, size: 10, color: Color(0xFF10B981)),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (isPartial || due > 0) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, thickness: 0.8, color: Color(0xFFE5E7EB)),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Paid',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${amountPaid.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Due',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${due.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── Details card ──────────────────────────────────────────
  Widget _buildDetailsCard(ClientModel client) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    String? formatShortDate(DateTime? date) {
      if (date == null) return null;
      return '${months[date.month]} ${date.day}';
    }

    final rows = <Widget>[
      _detailRow('Skin Type', client.skinType.isNotEmpty ? client.skinType : 'Not specified'),
    ];

    rows.add(const SizedBox(height: 8));
    rows.add(_detailRow('Hair Type', client.hairType.isNotEmpty ? client.hairType : 'Not specified'));

    final birthdayStr = formatShortDate(client.birthday);
    if (birthdayStr != null) {
      rows.add(const SizedBox(height: 8));
      rows.add(_detailRow('Birthday', birthdayStr));
    }

    final anniversaryStr = formatShortDate(client.anniversary);
    if (anniversaryStr != null) {
      rows.add(const SizedBox(height: 8));
      rows.add(_detailRow('Anniversary', anniversaryStr));
    }

    if (client.referredByInfo != null && client.referredByInfo!.name.isNotEmpty) {
      rows.add(const SizedBox(height: 8));
      rows.add(_detailRow(
        'Referred By',
        client.referredByInfo!.name,
        valueColor: const Color(0xFF9333EA),
        valueBold: true,
      ));
    }

    if (client.assignedToInfo != null && client.assignedToInfo!.name.isNotEmpty) {
      rows.add(const SizedBox(height: 8));
      rows.add(_detailRow(
        'Assigned To',
        client.assignedToInfo!.name,
        icon: Icons.person_outline,
        chipStyle: true,
      ));
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    Color? valueColor,
    bool valueBold = false,
    IconData? icon,
    bool chipStyle = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        chipStyle
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 12, color: const Color(0xFF10B981)),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      value,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              )
            : Text(
                value,
                style: TextStyle(
                  fontWeight: valueBold ? FontWeight.bold : FontWeight.w600,
                  fontSize: 13,
                  color: valueColor ?? Colors.black87,
                ),
              ),
      ],
    );
  }

  // ── Referral card ─────────────────────────────────────────
  Widget _buildReferralCard(ClientModel client) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(
                  Icons.link, Colors.purple.shade100, Colors.purple),
              const SizedBox(width: 8),
              const Text('Referral Code',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Share this code with friends',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 10),

          // Code box
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                Colors.purple.shade50,
                Colors.indigo.shade50
              ]),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  client.referralCode.isNotEmpty
                      ? client.referralCode
                      : '—',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple.shade700,
                    fontFamily: 'monospace',
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(
                        ClipboardData(text: client.referralCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Referral code copied!'),
                          duration: Duration(seconds: 2)),
                    );
                  },
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.purple,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.copy,
                        color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // SMS + Share
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final user = context.read<AuthController>().user;
                    final salonName = user?.salonName ?? 'BeltaLeap';
                    final code = client.referralCode.isNotEmpty ? client.referralCode : 'N/A';
                    final msg = 'Use my referral code $code at $salonName!';
                    final cleanPhone = client.phone.replaceAll(RegExp(r'[^0-9]'), '');
                    final uri = Uri.parse('sms:$cleanPhone?body=${Uri.encodeComponent(msg)}');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Unable to open SMS app')),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.sms_outlined, size: 15),
                  label: const Text('SMS',
                      style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    side: BorderSide(color: Colors.blue.shade100),
                    backgroundColor: Colors.blue.shade50,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final user = context.read<AuthController>().user;
                    final salonName = user?.salonName ?? 'BeltaLeap';
                    final code = client.referralCode.isNotEmpty ? client.referralCode : 'N/A';
                    final msg = 'Use my referral code $code at $salonName!';
                    Share.share(msg);
                  },
                  icon: const Icon(Icons.share_outlined, size: 15),
                  label: const Text('Share',
                      style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green,
                    side: BorderSide(color: Colors.green.shade100),
                    backgroundColor: Colors.green.shade50,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Bottom buttons ────────────────────────────────────────
  Widget _buildBottomButtons(ClientInfoController ctrl) {
    return Container(
      color: const Color(0xFFB57BEE),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                if (ctrl.client != null) {
                  final user = context.read<AuthController>().user;
                  if (user != null) {
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canUseCalendarAI,
                      adminControl: AdminControls.calendarAI,
                      deniedMessage:
                          'You do not have permission to access Calendar',
                      disabledMessage: 'Calendar features have been disabled',
                    );
                    if (!allowed) return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScheduleBookingView(client: ctrl.client),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.calendar_today, size: 18),
              label: const Text('Book',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade900,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                if (ctrl.client != null) {
                  final user = context.read<AuthController>().user;
                  if (user != null) {
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canBillClient,
                      adminControl: AdminControls.canCreateInvoice,
                      deniedMessage:
                          'You do not have permission to bill clients',
                      disabledMessage: 'Billing feature has been disabled',
                    );
                    if (!allowed) return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateInvoiceView(client: ctrl.client),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.currency_rupee, size: 18),
              label: const Text('Bill',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _iconBox(IconData icon, Color bg, Color iconColor) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 16, color: iconColor),
    );
  }

  // ── Celebration Banner & AI Offer ────────────────────────
  String _formatFullDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  int _yearsCount(DateTime? date) {
    if (date == null) return 0;
    final now = DateTime.now();
    int years = now.year - date.year;
    return years < 0 ? 0 : years;
  }

  Widget _buildCelebrationBanner(ClientModel client, {required bool isBirthday}) {
    final title = isBirthday ? '🎉 Happy Birthday!' : '🎉 Happy Anniversary!';
    final dateStr = isBirthday && client.birthday != null
        ? _formatFullDate(client.birthday!)
        : (!isBirthday && client.anniversary != null
            ? _formatFullDate(client.anniversary!)
            : _formatFullDate(DateTime.now()));
    final subtitle =
        isBirthday ? 'Make their day special! 🎂' : 'Make their day special! 💍';
    final iconData = isBirthday ? Icons.cake : Icons.favorite;
    final years = isBirthday
        ? _yearsCount(client.birthday)
        : _yearsCount(client.anniversary);
    final themeColor =
        isBirthday ? const Color(0xFFEC4899) : const Color(0xFFF43F5E);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isBirthday
              ? [const Color(0xFFEC4899), const Color(0xFF8B5CF6)]
              : [const Color(0xFFF43F5E), const Color(0xFF9333EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Icon(iconData, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateStr,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$years',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'years',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ElevatedButton.icon(
                onPressed: () =>
                    _showAiOfferModal(client, isBirthday: isBirthday),
                icon: const Icon(Icons.bolt,
                    size: 14, color: Color(0xFF6D28D9)),
                label: const Text(
                  'AI Offer',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D28D9),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.9),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAiOfferModal(ClientModel client, {required bool isBirthday}) {
    final user = context.read<AuthController>().user;
    if (user != null) {
      final allowed = checkPermission(
        context: context,
        user: user,
        permission: AppPermissions.canPromoteClient,
        adminControl: AdminControls.promotion,
        deniedMessage: 'You do not have permission to promote clients',
        disabledMessage: 'Promotion feature has been disabled',
      );
      if (!allowed) return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _AiCelebrationSheet(client: client, isBirthday: isBirthday),
    );
  }
}

class _AiCelebrationSheet extends StatefulWidget {
  final ClientModel client;
  final bool isBirthday;

  const _AiCelebrationSheet({
    required this.client,
    required this.isBirthday,
  });

  @override
  State<_AiCelebrationSheet> createState() => _AiCelebrationSheetState();
}

class _AiCelebrationSheetState extends State<_AiCelebrationSheet> {
  String? _message;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? prefs.getString('token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> _generate() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = context.read<AuthController>().user;
      final salonName = user?.salonName ?? 'BeltaLeap';
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.aiGenerateMessage);

      final body = jsonEncode({
        'type': widget.isBirthday ? 'birthday' : 'anniversary',
        'clientId': widget.client.id,
        'clientName': widget.client.name,
        'clientPhone': widget.client.phone,
        'customerType': widget.client.customerType,
        'totalVisits': widget.client.totalVisits,
        'totalSpent': widget.client.totalSpent,
        'businessName': salonName,
      });

      final response = await ApiClient.post(url, headers: headers, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          final msg = data['message']?.toString() ??
              data['reply']?.toString() ??
              data['text']?.toString() ??
              data['offerMessage']?.toString() ??
              '';
          if (msg.isNotEmpty) {
            if (mounted) {
              setState(() {
                _message = msg;
                _isLoading = false;
              });
            }
            return;
          }
        }
      }

      // Dynamic fallback using salonName and real client metadata
      final fallbackMsg = widget.isBirthday
          ? '🎉 Happy Birthday, ${widget.client.name}! 🎉\n\n'
            'Wishing you a day as radiant and beautiful as you are! As a valued ${widget.client.customerType} client with ${widget.client.totalVisits} visits at $salonName, we are thrilled to celebrate with you! ✨\n\n'
            '🎁 Special Birthday Offer:\n'
            'Enjoy an exclusive 25% OFF on your next pampering session at $salonName!'
          : '🎉 Happy Anniversary, ${widget.client.name}! 🎉\n\n'
            'Wishing you a lifetime of love, joy, and togetherness! As a cherished ${widget.client.customerType} client at $salonName (${widget.client.totalVisits} visits), we want to make your celebration extra special! ✨\n\n'
            '🎁 Special Anniversary Offer:\n'
            'Enjoy 25% OFF on any premium pampering package at $salonName!';

      if (mounted) {
        setState(() {
          _message = fallbackMsg;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('AI CELEBRATION GENERATION ERROR => $e');
      final user = context.read<AuthController>().user;
      final salonName = user?.salonName ?? 'BeltaLeap';
      final fallbackMsg = widget.isBirthday
          ? '🎉 Happy Birthday, ${widget.client.name}! 🎉\n\n'
            'Wishing you a day as radiant and beautiful as you are! As a valued ${widget.client.customerType} client with ${widget.client.totalVisits} visits at $salonName, we are thrilled to celebrate with you! ✨\n\n'
            '🎁 Special Birthday Offer:\n'
            'Enjoy an exclusive 25% OFF on your next pampering session at $salonName!'
          : '🎉 Happy Anniversary, ${widget.client.name}! 🎉\n\n'
            'Wishing you a lifetime of love, joy, and togetherness! As a cherished ${widget.client.customerType} client at $salonName (${widget.client.totalVisits} visits), we want to make your celebration extra special! ✨\n\n'
            '🎁 Special Anniversary Offer:\n'
            'Enjoy 25% OFF on any premium pampering package at $salonName!';

      if (mounted) {
        setState(() {
          _message = fallbackMsg;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isBirthday ? '🎉 Birthday Message' : '🎉 Anniversary Message';

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF2F8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFCE7F3)),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF9333EA)),
                  SizedBox(height: 12),
                  Text(
                    'Generating AI Celebration Offer...',
                    style: TextStyle(color: Color(0xFF9333EA), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          else if (_error != null && _message == null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                children: [
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _generate,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF2F8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFCE7F3)),
              ),
              child: Text(
                _message ?? '',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),
            ),
          const SizedBox(height: 20),
          if (!_isLoading && _message != null)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _message!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Message copied to clipboard!')),
                      );
                    },
                    icon: const Icon(Icons.copy_outlined,
                        size: 18, color: Colors.black87),
                    label: const Text(
                      'Copy',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F4F6),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final cleanPhone =
                          widget.client.phone.replaceAll(RegExp(r'\D'), '');
                      final waUrl = Uri.parse(
                        'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(_message!)}',
                      );
                      if (await canLaunchUrl(waUrl)) {
                        await launchUrl(waUrl,
                            mode: LaunchMode.externalApplication);
                      } else {
                        final smsUri = Uri.parse(
                            'sms:${widget.client.phone}?body=${Uri.encodeComponent(_message!)}');
                        if (await canLaunchUrl(smsUri)) {
                          await launchUrl(smsUri);
                        }
                      }
                    },
                    icon: const Icon(Icons.chat_outlined,
                        size: 18, color: Colors.white),
                    label: const Text(
                      'WhatsApp',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}