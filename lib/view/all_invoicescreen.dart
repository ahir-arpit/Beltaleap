
// ============================================================
// FILE: all_invoices_view.dart
// DESCRIPTION: All Invoices Screen — View Only
// CONTROLLERS USED:
//   → InvoiceController  (ChangeNotifier via Provider)
//   → ClientController   (ChangeNotifier via Provider — for client filter)
// FEATURES:
//   → Filter by Payment Status (All | Pending | Partial | Paid)
//   → Filter by Client (dropdown from unique clients in invoices)
//   → Invoice card: #INV, client, date, phone, total, paid, due
//   → Actions: Call | Message | Payment | Edit | Delete
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/all_invoicecontroller.dart';
import 'package:salon_app/model/all_invoice_model.dart';
import 'package:url_launcher/url_launcher.dart'; // ⚠️ add url_launcher to pubspec.yaml

// ⚠️ Update import paths to match your project
// import 'package:salon_app/model/invoice_model.dart';
// import 'package:salon_app/controllers/invoice_controller.dart';
// import 'package:salon_app/controllers/client_controller.dart';

// ============================================================
// SECTION: AllInvoicesView — Stateful (needs dropdown open state)
// ============================================================
class AllInvoicesView extends StatefulWidget {
  const AllInvoicesView({super.key});

  @override
  State<AllInvoicesView> createState() => _AllInvoicesViewState();
}

class _AllInvoicesViewState extends State<AllInvoicesView> {

  // Local state: client dropdown open/close
  bool _clientDropdownOpen = false;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    // ✅ InvoiceController.fetchInvoices() — load invoices on screen open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvoiceController>().fetchInvoices();
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA467DC), // Purple background

      // ✅ NO AppBar — top header removed as requested
      body: SafeArea(
        child: Column(
          children: [

            // ── Purple Header Card (Filters) ───────────────────────────────
            _buildFilterHeaderCard(),

            // ── Invoice List ───────────────────────────────────────────────
            Expanded(
              child: Consumer<InvoiceController>(
                builder: (context, invoiceCtrl, _) {

                  // Loading state
                  if (invoiceCtrl.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  // Error state
                  if (invoiceCtrl.error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.white70, size: 40),
                          const SizedBox(height: 8),
                          Text(invoiceCtrl.error!,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
                              textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: invoiceCtrl.refresh,
                            child: const Text('Retry',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                  }

                  // Empty state
                  if (invoiceCtrl.invoices.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 48, color: Colors.white.withOpacity(0.4)),
                          const SizedBox(height: 12),
                          Text('No invoices found',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 14)),
                        ],
                      ),
                    );
                  }

                  // ✅ Invoice list — InvoiceController.invoices (filtered)
                  return RefreshIndicator(
                    onRefresh: invoiceCtrl.refresh,
                    color: const Color(0xFFA855F7),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 100),
                      itemCount: invoiceCtrl.invoices.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final invoice = invoiceCtrl.invoices[index];
                        return _buildInvoiceCard(invoice, invoiceCtrl);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // WIDGET: Filter Header Card (purple gradient)
  // ✅ InvoiceController.setStatusFilter() — status chips
  // ✅ InvoiceController.setClientFilter() — client dropdown
  // ✅ InvoiceController.uniqueClients     — client dropdown items
  // ============================================================
  Widget _buildFilterHeaderCard() {
    return Consumer<InvoiceController>(
      builder: (context, invoiceCtrl, _) {
        return Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF752FED), Color(0xFF9125BF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Back + Title row
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.chevron_left,
                          color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('All Invoices',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                ],
              ),

              const SizedBox(height: 16),

              // ── Status Filter Chips ──────────────────────────────────────
              const Text('Filter by Payment Status',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All Status', 'Pending', 'Partial', 'Paid']
                      .map((status) {
                    final isActive =
                        invoiceCtrl.statusFilter == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () {
                          // ✅ InvoiceController: filter invoices by status
                          invoiceCtrl.setStatusFilter(status);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(status,
                            style: TextStyle(
                              color: isActive
                                  ? const Color(0xFF6B21A8)
                                  : Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // ── Client Filter Dropdown ────────────────────────────────────
              const Text('Filter by Client',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),

              // Dropdown button
              GestureDetector(
                onTap: () =>
                    setState(() => _clientDropdownOpen = !_clientDropdownOpen),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Show selected client name or "All Clients"
                      Text(
                        invoiceCtrl.clientFilter == 'All Clients'
                            ? 'All Clients'
                            : invoiceCtrl.uniqueClients
                                .firstWhere(
                                  (c) => c['id'] == invoiceCtrl.clientFilter,
                                  orElse: () => {'name': 'All Clients'},
                                )['name']!,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                      AnimatedRotation(
                        turns: _clientDropdownOpen ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.keyboard_arrow_down,
                            color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ),
              ),

              // Dropdown options
              if (_clientDropdownOpen) ...[
                const SizedBox(height: 4),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      // "All Clients" option
                      _clientDropdownItem(
                        name: 'All Clients',
                        isSelected: invoiceCtrl.clientFilter == 'All Clients',
                        onTap: () {
                          // ✅ InvoiceController: reset client filter
                          invoiceCtrl.setClientFilter('All Clients');
                          setState(() => _clientDropdownOpen = false);
                        },
                      ),
                      // ✅ InvoiceController.uniqueClients — from loaded invoices
                      ...invoiceCtrl.uniqueClients.map((client) =>
                        _clientDropdownItem(
                          name: client['name']!,
                          isSelected:
                              invoiceCtrl.clientFilter == client['id'],
                          onTap: () {
                            // ✅ InvoiceController: filter by this clientId
                            invoiceCtrl.setClientFilter(client['id']!);
                            setState(() => _clientDropdownOpen = false);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // Client dropdown item
  Widget _clientDropdownItem({
    required String name,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFEDE9FE)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(name,
          style: TextStyle(
            fontSize: 13,
            fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected
                ? const Color(0xFF6B21A8)
                : const Color(0xFF374151),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // WIDGET: Invoice Card
  // Matches screenshot exactly:
  //   #INV000019  [Paid badge]              ₹224
  //   Naveen Kumawat                   Paid: ₹209
  //   May 28, 2026                      Due: ₹15
  //   +919928985564
  //   ─────────────────────────────────────────
  //   📞 Call  💬 Message  💰 Payment  ✏️ Edit  🗑 Delete  →
  // ============================================================
  Widget _buildInvoiceCard(
    InvoiceModel invoice,
    InvoiceController invoiceCtrl,
  ) {
    // Status badge color
    Color badgeColor;
    switch (invoice.paymentStatus) {
      case 'paid':
        badgeColor = const Color(0xFF22C55E); // green
        break;
      case 'partial':
        badgeColor = const Color(0xFFF59E0B); // amber
        break;
      default:
        badgeColor = const Color(0xFFEF4444); // red
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF752FED), Color(0xFF9125BF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [

          // ── Top Row: Invoice info + Amounts ─────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Left: Invoice number, name, date, phone
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Invoice number + Status badge
                    Row(
                      children: [
                        Text(
                          // ✅ InvoiceModel.displayNumber → "#INV000019"
                          invoice.displayNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            // ✅ InvoiceModel.displayStatus → "Paid"
                            invoice.displayStatus,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // ✅ InvoiceModel.client.name
                    Text(invoice.client.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),

                    const SizedBox(height: 2),

                    // ✅ InvoiceModel.displayDate → "May 28, 2026"
                    Text(invoice.displayDate,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 11)),

                    const SizedBox(height: 1),

                    // ✅ InvoiceModel.client.phone
                    Text(invoice.client.phone,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 11)),
                  ],
                ),
              ),

              // Right: Total, Paid, Due
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // ✅ InvoiceModel.displayTotal → "₹224"
                  Text(invoice.displayTotal,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),

                  const SizedBox(height: 2),

                  // ✅ InvoiceModel.displayAmountPaid → "₹209"
                  Text('Paid: ${invoice.displayAmountPaid}',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 11)),

                  const SizedBox(height: 1),

                  // ✅ InvoiceModel.displayAmountDue → "₹15" (red)
                  Text('Due: ${invoice.displayAmountDue}',
                    style: const TextStyle(
                        color: Color(0xFFFCA5A5), // red-300
                        fontSize: 11)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Divider ──────────────────────────────────────────────────────
          Divider(color: Colors.white.withOpacity(0.2), height: 1),

          const SizedBox(height: 10),

          // ── Bottom Row: Action buttons + Arrow ───────────────────────────
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [

                    // 📞 Call
                    _actionBtn(
                      icon: Icons.phone,
                      label: 'Call',
                      color: Colors.white.withOpacity(0.9),
                      onTap: () {
                        // ✅ InvoiceModel.client.phone — launch phone dialer
                        _launchPhone(invoice.client.phone);
                      },
                    ),

                    const SizedBox(width: 12),

                    // 💬 Message
                    _actionBtn(
                      icon: Icons.chat_bubble_outline,
                      label: 'Message',
                      color: Colors.white.withOpacity(0.9),
                      onTap: () {
                        // ✅ InvoiceModel.client.phone — launch SMS
                        _launchSms(invoice.client.phone);
                      },
                    ),

                    const SizedBox(width: 12),

                    // 💰 Payment
                    _actionBtn(
                      icon: Icons.currency_rupee,
                      label: 'Payment',
                      color: Colors.white.withOpacity(0.9),
                      onTap: () {
                        // ✅ InvoiceController.updatePayment() — show payment sheet
                        _showPaymentSheet(invoice, invoiceCtrl);
                      },
                    ),

                    const SizedBox(width: 12),

                    // ✏️ Edit
                    _actionBtn(
                      icon: Icons.edit_outlined,
                      label: 'Edit',
                      color: Colors.white.withOpacity(0.9),
                      onTap: () {
                        // ✅ Navigate to edit invoice screen
                        // Navigator.push(context, MaterialPageRoute(
                        //   builder: (_) => EditInvoiceView(invoice: invoice)));
                      },
                    ),

                    const SizedBox(width: 12),

                    // 🗑 Delete
                    _actionBtn(
                      icon: Icons.delete_outline,
                      label: 'Delete',
                      color: const Color(0xFFFCA5A5), // red-300
                      onTap: () {
                        // ✅ InvoiceController.deleteInvoice() — confirm then delete
                        _confirmDelete(invoice, invoiceCtrl);
                      },
                    ),
                  ],
                ),
              ),

              // Arrow icon
              Icon(Icons.chevron_right,
                  color: Colors.white.withOpacity(0.6), size: 18),
            ],
          ),
        ],
      ),
    );
  }

  // ── Action button helper ──────────────────────────────────────────────────
  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }

  // ============================================================
  // BOTTOM SHEET: Payment Update
  // ✅ InvoiceController.updatePayment(id, amountPaid, status)
  // ============================================================
  void _showPaymentSheet(
    InvoiceModel invoice,
    InvoiceController invoiceCtrl,
  ) {
    final amountCtrl = TextEditingController(
      text: invoice.amountPaid.toStringAsFixed(0),
    );
    String selectedStatus = invoice.paymentStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, sheetSetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text('Update Payment — ${invoice.displayNumber}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold,
                        color: Color(0xFF374151))),

                  const SizedBox(height: 4),
                  Text('Total: ${invoice.displayTotal}  •  Due: ${invoice.displayAmountDue}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF9CA3AF))),

                  const SizedBox(height: 16),

                  // Amount Paid input
                  const Text('Amount Paid (₹)',
                    style: TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151))),
                  const SizedBox(height: 6),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    decoration: InputDecoration(
                      hintText: '0',
                      prefixText: '₹ ',
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: Color(0xFFA855F7), width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Payment Status
                  const Text('Payment Status',
                    style: TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF374151))),
                  const SizedBox(height: 8),

                  Row(
                    children: ['paid', 'partial', 'pending'].map((s) {
                      final isSelected = selectedStatus == s;
                      final color = s == 'pending'
                          ? const Color(0xFFEF4444)
                          : const Color(0xFFA855F7);
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              sheetSetState(() => selectedStatus = s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: EdgeInsets.only(
                                right: s != 'pending' ? 6 : 0),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color
                                  : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              s[0].toUpperCase() + s.substring(1),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF9CA3AF),
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final paid = double.tryParse(amountCtrl.text) ?? 0;
                        Navigator.pop(ctx);
                        // ✅ InvoiceController.updatePayment()
                        await invoiceCtrl.updatePayment(
                          invoiceId:     invoice.id,
                          amountPaid:    paid,
                          paymentStatus: selectedStatus,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA855F7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Save Payment',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // DIALOG: Confirm Delete
  // ✅ InvoiceController.deleteInvoice(id)
  // ============================================================
  void _confirmDelete(
    InvoiceModel invoice,
    InvoiceController invoiceCtrl,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Invoice',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Text(
          'Delete ${invoice.displayNumber} for ${invoice.client.name}?\nThis cannot be undone.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // ✅ InvoiceController.deleteInvoice()
              await invoiceCtrl.deleteInvoice(invoice.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── URL Launchers ─────────────────────────────────────────────────────────

  Future<void> _launchPhone(String phone) async {
    // Clean phone: remove spaces, dashes
    final cleaned = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    final uri = Uri.parse('tel:$cleaned');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  Future<void> _launchSms(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    final uri = Uri.parse('sms:$cleaned');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }
}

