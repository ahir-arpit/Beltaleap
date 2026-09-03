import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/client_infocontroller.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/view/add_client.dart';
import 'package:salon_app/view/booking_view.dart';
import 'package:salon_app/view/client_billings_screen.dart';
import 'package:salon_app/view/create_invoice.dart';
import 'package:salon_app/view/schedule_booking_view.dart';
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
    return Column(
      children: [
        _buildHeader(client, ctrl),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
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
              // Back + Edit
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
                  GestureDetector(
                    onTap: () async {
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
                    child: const Icon(Icons.edit_outlined,
                        color: Colors.white),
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
                          size: 16, color: Colors.white),
                      label: const Text('Call',
                          style: TextStyle(
                              color: Colors.white, fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: Colors.white.withOpacity(0.4)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _sendMessage(client.phone),
                      icon: const Icon(Icons.message_outlined,
                          size: 16, color: Colors.white),
                      label: const Text('Message',
                          style: TextStyle(
                              color: Colors.white, fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: Colors.white.withOpacity(0.4)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Visits | Spent | Referrals
              Row(
                children: [
                  _statItem('${client.totalVisits}', 'Visits'),
                  _divider(),
                  _statItem(
                      '₹${ctrl.totalSpent.toStringAsFixed(0)}', 'Spent'),
                  _divider(),
                  _statItem('${client.referrals}', 'Referrals'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.7), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
        width: 1, height: 32, color: Colors.white.withOpacity(0.3));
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
                      builder: (_) => const BookingView(initialSelectedIndex: 0),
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

    final amount = inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0;
    final rawStatus = (inv['paymentStatus'] ?? inv['status'] ?? 'Pending').toString();
    final isPaid = rawStatus.toLowerCase() == 'paid';
    final status = isPaid ? 'Paid' : (rawStatus.isNotEmpty ? rawStatus[0].toUpperCase() + rawStatus.substring(1) : 'Pending');

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Row(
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
                    '₹$amount',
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
                      color: isPaid ? const Color(0xFF10B981) : Colors.orange,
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
    );
  }

  // ── Details card ──────────────────────────────────────────
  Widget _buildDetailsCard(ClientModel client) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Details',
              style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          _detailRow('Skin Type',
              client.skinType.isNotEmpty
                  ? client.skinType
                  : 'Not specified'),
          const SizedBox(height: 8),
          _detailRow('Hair Type',
              client.hairType.isNotEmpty
                  ? client.hairType
                  : 'Not specified'),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style:
                const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13)),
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
                  onPressed: () {
                    // TODO: send SMS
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
                    // TODO: share referral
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
}