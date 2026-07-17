import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/client_infocontroller.dart';
import 'package:salon_app/model/client_model.dart';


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
        _buildHeader(client),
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
        _buildBottomButtons(),
      ],
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _buildHeader(ClientModel client) {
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
                    onTap: () {
                      // TODO: navigate to edit client
                    },
                    child: const Icon(Icons.edit_outlined,
                        color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Avatar + Name + Badge + Phone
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            client.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.pink.shade400,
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
                      const SizedBox(height: 2),
                      Text(
                        client.phone,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Call + Message buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // TODO: launch phone
                      },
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
                      onPressed: () {
                        // TODO: launch WhatsApp/SMS
                      },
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
                      '₹${client.totalSpent.toStringAsFixed(0)}', 'Spent'),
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
                  // TODO: book appointment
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
          else
            ...ctrl.appointments.map((appt) => _appointmentItem(appt)),
        ],
      ),
    );
  }

  Widget _appointmentItem(Map<String, dynamic> appt) {
    // Safely read fields from raw JSON
    final serviceName = appt['serviceName']
            ?? appt['service']?['name']
            ?? appt['title']
            ?? 'Service';

    final status = appt['status'] ?? 'Upcoming';

    String dateLabel = '';
    if (appt['date'] != null) {
      final dt = DateTime.tryParse(appt['date'].toString());
      if (dt != null) {
        const months = [
          '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        dateLabel = '${months[dt.month]} ${dt.day}, ${dt.year}';
      }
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
                horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.purple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold),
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
                onTap: () {
                  // TODO: create bill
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
          else
            ...ctrl.invoices.map((inv) => _invoiceItem(inv)),
        ],
      ),
    );
  }

  Widget _invoiceItem(Map<String, dynamic> inv) {
    final name = inv['service'] ?? inv['title'] ?? 'Invoice';
    final amount = inv['amount'] ?? inv['total'] ?? 0;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600)),
          Text('₹$amount',
              style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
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
  Widget _buildBottomButtons() {
    return Container(
      color: const Color(0xFFB57BEE),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // TODO: navigate to book appointment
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
                // TODO: navigate to create bill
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