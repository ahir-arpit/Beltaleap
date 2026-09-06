import 'package:flutter/material.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:url_launcher/url_launcher.dart';

class PromoteMessageScreen extends StatefulWidget {
  final List<ClientModel> selectedClients;

  const PromoteMessageScreen({super.key, required this.selectedClients});

  @override
  State<PromoteMessageScreen> createState() => _PromoteMessageScreenState();
}

class _PromoteMessageScreenState extends State<PromoteMessageScreen> {
  // ── Constants ─────────────────────────────────────────────
  static const _purple = Color(0xFF752FED);
  static const _deepPurple = Color(0xFF9125BF);

  // ── State ─────────────────────────────────────────────────
  final TextEditingController _msgController = TextEditingController();
  String _sendVia = 'whatsapp'; // 'whatsapp' | 'sms'
  bool _isSending = false;

  // ── Quick message templates ───────────────────────────────
  final List<Map<String, String>> _templates = [
    {
      'label': '🎉 Festival Offer',
      'text':
          'Hi {name}! 🎉 Special festival offer just for you — Get 20% OFF on all services this week. Book now: Call us today!',
    },
    {
      'label': '💇 Hair Package',
      'text':
          'Hi {name}! 💇 Exclusive hair care package starting at ₹499. Includes cut + spa + styling. Limited slots available!',
    },
    {
      'label': '🌸 Skin Care',
      'text':
          'Hi {name}! 🌸 Pamper yourself with our premium skin care treatments. Book a facial today and get a FREE cleanup!',
    },
    {
      'label': '⭐ VIP Invite',
      'text':
          'Hi {name}! ⭐ You are invited to our VIP member exclusive event. Special discounts + complimentary services await!',
    },
  ];

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  // ── Send via WhatsApp ─────────────────────────────────────
  Future<void> _sendMessages() async {
    final msg = _msgController.text.trim();
    if (msg.isEmpty) {
      _showSnack('Please enter a message first', isError: true);
      return;
    }

    setState(() => _isSending = true);

    int sent = 0;
    for (final client in widget.selectedClients) {
      // Replace {name} placeholder
      final personalised = msg.replaceAll('{name}', client.name);

      // Clean phone number
      String phone = client.phone.replaceAll(RegExp(r'[^\d+]'), '');
      if (!phone.startsWith('+')) phone = '+91$phone';

      Uri uri;
      if (_sendVia == 'whatsapp') {
        uri = Uri.parse(
          'https://wa.me/${phone.replaceAll('+', '')}?text=${Uri.encodeComponent(personalised)}',
        );
      } else {
        uri = Uri.parse('sms:$phone?body=${Uri.encodeComponent(personalised)}');
      }

      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          sent++;
          // Add small delay for multiple clients
          if (widget.selectedClients.length > 1) {
            await Future.delayed(const Duration(milliseconds: 800));
          }
        }
      } catch (_) {}
    }

    setState(() => _isSending = false);

    if (sent > 0) {
      _showSnack('Message sent to $sent customer${sent > 1 ? 's' : ''}! ✅');
    } else {
      _showSnack('Could not open messaging app', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[600] : Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // ── Gradient Header ──────────────────────────────
          _buildHeader(context),

          // ── Content ──────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Selected customers chips ─────────────
                  _buildSelectedCustomers(),
                  const SizedBox(height: 16),

                  // ── Send via toggle ──────────────────────
                  _buildSendViaToggle(),
                  const SizedBox(height: 16),

                  // ── Quick templates ──────────────────────
                  _buildTemplates(),
                  const SizedBox(height: 16),

                  // ── Message box ─────────────────────────
                  _buildMessageBox(),
                  const SizedBox(height: 80), // button space
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Send Button ──────────────────────────────────────
      bottomNavigationBar: _buildSendButton(),
    );
  }

  // ── Header (same gradient as Clients screen) ──────────────
  Widget _buildHeader(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF752FED), Color(0xFF9125BF)],
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
    ),
    padding: EdgeInsets.fromLTRB(
      16,
      MediaQuery.of(context).padding.top + 12,
      16,
      16,
    ),
    child: Row(
      children: [
        // Back button
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
        const SizedBox(width: 12),

        // ⚡ icon + title
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.pink.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 8),
        const Text(
          'Promote',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),

        const Spacer(),

        // Customer count badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${widget.selectedClients.length} customers',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  // ── Selected Customers Chips ──────────────────────────────
  Widget _buildSelectedCustomers() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.people_rounded, color: _purple, size: 18),
            const SizedBox(width: 8),
            const Text(
              'Sending to',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const Spacer(),
            Text(
              '${widget.selectedClients.length} selected',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: widget.selectedClients
              .map((c) => _buildCustomerChip(c))
              .toList(),
        ),
      ],
    ),
  );

  Widget _buildCustomerChip(ClientModel client) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: _purple.withOpacity(0.08),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _purple.withOpacity(0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: _purple,
          child: Text(
            client.initial,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          client.name,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _purple,
          ),
        ),
      ],
    ),
  );

  // ── Send Via Toggle ───────────────────────────────────────
  Widget _buildSendViaToggle() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Send via',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildViaOption(
              value: 'whatsapp',
              icon: Icons.chat_rounded,
              label: 'WhatsApp',
              color: const Color(0xFF25D366),
            ),
            const SizedBox(width: 10),
            _buildViaOption(
              value: 'sms',
              icon: Icons.sms_rounded,
              label: 'SMS',
              color: Colors.blue[600]!,
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildViaOption({
    required String value,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final selected = _sendVia == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _sendVia = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.1) : Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : Colors.grey[200]!,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? color : Colors.grey[400], size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? color : Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Quick Templates ───────────────────────────────────────
  Widget _buildTemplates() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(left: 4, bottom: 10),
        child: Text(
          'Quick Templates',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ),
      SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _templates.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final t = _templates[i];
            return GestureDetector(
              onTap: () => setState(() => _msgController.text = t['text']!),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_purple, _deepPurple],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  t['label']!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );

  // ── Message Box ───────────────────────────────────────────
  Widget _buildMessageBox() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Message',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Use {name} for personalisation',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.orange[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _msgController,
          maxLines: 6,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText:
                'Type your promotional message here...\n\nTip: Use {name} to personalise for each customer.',
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _purple, width: 1.5),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    ),
  );

  // ── Send Button ───────────────────────────────────────────
  Widget _buildSendButton() => Container(
    padding: EdgeInsets.fromLTRB(
      16,
      12,
      16,
      MediaQuery.of(context).padding.bottom + 16,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isSending ? null : _sendMessages,
        style: ElevatedButton.styleFrom(
          backgroundColor: _purple,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isSending
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _sendVia == 'whatsapp'
                        ? Icons.chat_rounded
                        : Icons.sms_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Send via ${_sendVia == 'whatsapp' ? 'WhatsApp' : 'SMS'} to ${widget.selectedClients.length} customer${widget.selectedClients.length > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}
