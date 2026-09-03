import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/client_infocontroller.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/view/create_invoice.dart';

class ClientBillingsScreen extends StatefulWidget {
  final ClientModel client;

  const ClientBillingsScreen({super.key, required this.client});

  @override
  State<ClientBillingsScreen> createState() => _ClientBillingsScreenState();
}

class _ClientBillingsScreenState extends State<ClientBillingsScreen> {
  String _selectedTab = 'All'; // 'All' | 'Due' | 'Paid'
  final Map<String, TextEditingController> _amountControllers = {};
  final Map<String, String> _paymentMethods = {};
  final Map<String, bool> _isSubmitting = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ClientInfoController>().loadInvoices(widget.client.id);
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _amountControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _getAmountController(String invId, double dueAmount) {
    if (!_amountControllers.containsKey(invId)) {
      _amountControllers[invId] = TextEditingController(
        text: dueAmount > 0 ? dueAmount.toStringAsFixed(0) : '',
      );
    }
    return _amountControllers[invId]!;
  }

  String _getPaymentMethod(String invId) {
    return _paymentMethods[invId] ?? 'Cash';
  }

  Future<void> _recordPayment(
      String invId, double currentPaid, double totalAmount, ClientInfoController ctrl) async {
    final amountText = _getAmountController(invId, totalAmount - currentPaid).text.trim();
    final amountToPay = double.tryParse(amountText) ?? 0.0;

    if (amountToPay <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid payment amount')),
      );
      return;
    }

    setState(() => _isSubmitting[invId] = true);

    try {
      final method = _getPaymentMethod(invId).toLowerCase();

      // Call primary endpoint: POST /api/invoices/:id/partial-payment
      await ApiService.recordPartialPayment(
        invoiceId: invId,
        amount: amountToPay,
        paymentMethod: method,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Partial payment recorded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        ctrl.loadInvoices(widget.client.id);
      }
    } catch (e) {
      // Fallback to legacy endpoint if partial-payment endpoint fails
      try {
        final method = _getPaymentMethod(invId);
        final newTotalPaid = currentPaid + amountToPay;

        await ApiService.updateInvoicePayment(
          invoiceId: invId,
          body: {
            'amountPaid': newTotalPaid,
            'paymentStatus': newTotalPaid >= totalAmount ? 'paid' : 'partial',
            'paymentMethod': method,
          },
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment recorded successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          ctrl.loadInvoices(widget.client.id);
        }
      } catch (err) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to record payment: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting[invId] = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Provider.of<ClientInfoController>(context, listen: false),
      child: Consumer<ClientInfoController>(
        builder: (context, ctrl, _) {
          final allInvoices = ctrl.invoices;

          // Compute Metrics
          final totalBills = allInvoices.length;

          double totalBilled = 0.0;
          double totalDue = 0.0;

          for (final inv in allInvoices) {
            final tot = double.tryParse((inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0).toString()) ?? 0.0;
            final paid = double.tryParse((inv['amountPaid'] ?? (inv['paymentStatus']?.toString().toLowerCase() == 'paid' ? tot : 0)).toString()) ?? 0.0;
            final dueFromSchema = inv['amountDue'] != null ? double.tryParse(inv['amountDue'].toString()) : null;
            final due = dueFromSchema ?? (tot - paid).clamp(0.0, double.infinity);

            totalBilled += tot;
            totalDue += due;
          }

          // Filter by Tab
          final dueInvoices = allInvoices.where((inv) {
            final status = (inv['paymentStatus'] ?? inv['status'] ?? '').toString().toLowerCase();
            final tot = double.tryParse((inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0).toString()) ?? 0.0;
            final paid = double.tryParse((inv['amountPaid'] ?? (status == 'paid' ? tot : 0)).toString()) ?? 0.0;
            final dueFromSchema = inv['amountDue'] != null ? double.tryParse(inv['amountDue'].toString()) : null;
            final due = dueFromSchema ?? (tot - paid);
            return status == 'pending' || status == 'partial' || due > 0;
          }).toList();

          final paidInvoices = allInvoices.where((inv) {
            final status = (inv['paymentStatus'] ?? inv['status'] ?? '').toString().toLowerCase();
            final tot = double.tryParse((inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0).toString()) ?? 0.0;
            final paid = double.tryParse((inv['amountPaid'] ?? (status == 'paid' ? tot : 0)).toString()) ?? 0.0;
            final dueFromSchema = inv['amountDue'] != null ? double.tryParse(inv['amountDue'].toString()) : null;
            final due = dueFromSchema ?? (tot - paid);
            return status == 'paid' || (tot > 0 && due <= 0);
          }).toList();

          List<Map<String, dynamic>> displayedInvoices = [];
          if (_selectedTab == 'All') {
            displayedInvoices = allInvoices;
          } else if (_selectedTab == 'Due') {
            displayedInvoices = dueInvoices;
          } else if (_selectedTab == 'Paid') {
            displayedInvoices = paidInvoices;
          }

          return Scaffold(
            backgroundColor: const Color(0xFFB57BEE),
            body: SafeArea(
              child: Column(
                children: [
                  // ── Header Card ─────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Back + Avatar + Client Info
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.chevron_left, color: Colors.white, size: 22),
                              ),
                            ),
                            const SizedBox(width: 12),
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.purple.shade300,
                              child: Text(
                                widget.client.initial,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.client.name.isEmpty ? 'Client' : widget.client.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (widget.client.phone.isNotEmpty)
                                  Text(
                                    widget.client.phone,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () async {
                                final res = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CreateInvoiceView(client: widget.client),
                                  ),
                                );
                                if (res == true && mounted) {
                                  ctrl.loadInvoices(widget.client.id);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.add, color: Color(0xFF9B3FD4), size: 16),
                                    SizedBox(width: 4),
                                    Text(
                                      'Create Bill',
                                      style: TextStyle(
                                        color: Color(0xFF9B3FD4),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Stat Boxes: Total Bills | Total Billed | Total Due
                        Row(
                          children: [
                            Expanded(
                              child: _statCard('Total Bills', '$totalBills', Colors.white.withOpacity(0.15)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _statCard('Total Billed', '₹${totalBilled.toStringAsFixed(0)}', Colors.white.withOpacity(0.2)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _statCard('Total Due', '₹${totalDue.toStringAsFixed(0)}', Colors.white.withOpacity(0.25)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Bulk Payment Button (if due > 0)
                        if (totalDue > 0) ...[
                          GestureDetector(
                            onTap: () {
                              // Bulk payment trigger
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.attach_money, size: 16, color: Color(0xFF10B981)),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Bulk Payment (₹${totalDue.toStringAsFixed(0)})',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Filter Tabs: All | Due | Paid
                        Row(
                          children: [
                            Expanded(child: _tabButton('All', 'All (${allInvoices.length})')),
                            const SizedBox(width: 8),
                            Expanded(child: _tabButton('Due', 'Due (${dueInvoices.length})')),
                            const SizedBox(width: 8),
                            Expanded(child: _tabButton('Paid', 'Paid (${paidInvoices.length})')),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Invoices List / Empty State ───────────────────────
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                      child: ctrl.isBillsLoading
                          ? const Center(child: CircularProgressIndicator(color: Colors.white))
                          : displayedInvoices.isEmpty
                              ? _buildEmptyState()
                              : ListView.separated(
                                  itemCount: displayedInvoices.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    return _buildInvoiceCard(displayedInvoices[index], ctrl);
                                  },
                                ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Stat Box Widget ─────────────────────────────────────────
  Widget _statCard(String label, String value, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab Button ──────────────────────────────────────────────
  Widget _tabButton(String key, String label) {
    final bool isActive = _selectedTab == key;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = key),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? (key == 'Due' ? const Color(0xFFFF3B30) : const Color(0xFF9B3FD4))
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  // ── Empty State ─────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          _selectedTab == 'Due'
              ? 'No due invoices'
              : _selectedTab == 'Paid'
                  ? 'No paid invoices'
                  : 'No invoices found',
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ── Detailed Invoice Card ───────────────────────────────────
  Widget _buildInvoiceCard(Map<String, dynamic> inv, ClientInfoController ctrl) {
    final invId = inv['_id']?.toString() ?? inv['id']?.toString() ?? '';
    final invNum = inv['invoiceNumber'] ??
        inv['invoice_number'] ??
        (invId.isNotEmpty ? '#${invId.substring(0, 6)}' : '#INV');

    String dateStr = '';
    if (inv['date'] != null || inv['createdAt'] != null) {
      final dt = DateTime.tryParse((inv['date'] ?? inv['createdAt']).toString());
      if (dt != null) {
        const months = [
          '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        dateStr = '${months[dt.month]} ${dt.day}, ${dt.year}';
      }
    }

    final total = double.tryParse((inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0).toString()) ?? 0.0;
    final status = (inv['paymentStatus'] ?? inv['status'] ?? 'Pending').toString();
    final isPaid = status.toLowerCase() == 'paid';
    final amountPaid = double.tryParse((inv['amountPaid'] ?? (isPaid ? total : 0)).toString()) ?? 0.0;
    final due = (total - amountPaid).clamp(0.0, double.infinity);

    final items = inv['items'] is List ? List.from(inv['items']) : [];

    final isSubmitting = _isSubmitting[invId] ?? false;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Invoice Number + Date | Amount + Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invNum,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  if (dateStr.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  Builder(builder: (_) {
                    final statusLower = status.toLowerCase();
                    final isPartial = statusLower == 'partial';
                    final isPaidStatus = statusLower == 'paid' || isPaid;

                    final bgColor = isPaidStatus
                        ? const Color(0xFFE8F5E9)
                        : (isPartial ? const Color(0xFFFFF3E0) : const Color(0xFFFFECEC));
                    final textColor = isPaidStatus
                        ? const Color(0xFF2E7D32)
                        : (isPartial ? const Color(0xFFE65100) : const Color(0xFFE53935));
                    final statusLabel = isPaidStatus
                        ? 'Paid'
                        : (isPartial ? 'Partial' : 'Pending');

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Metrics Summary Box (Total | Paid | Due)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF3F4F6)),
            ),
            child: Row(
              children: [
                Expanded(child: _metricCol('Total', '₹${total.toStringAsFixed(0)}', Colors.black87)),
                Expanded(child: _metricCol('Paid', '₹${amountPaid.toStringAsFixed(0)}', const Color(0xFF10B981))),
                Expanded(child: _metricCol('Due', '₹${due.toStringAsFixed(0)}', const Color(0xFFEF4444))),
              ],
            ),
          ),

          // Row 3: Items Breakdown (if present)
          if (items.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Items',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF5FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: items.map((item) {
                  final name = item['name'] ?? item['service']?['name'] ?? 'Item';
                  final qty = item['quantity'] ?? item['qty'] ?? 1;
                  final price = item['price'] ?? item['total'] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$name x$qty', style: const TextStyle(fontSize: 12, color: Colors.black87)),
                        Text('₹$price', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          // Row 4: Payment History Section
          Builder(builder: (_) {
            final paymentsList = inv['payments'] is List
                ? List.from(inv['payments'])
                : (inv['paymentHistory'] is List ? List.from(inv['paymentHistory']) : []);

            final history = paymentsList.isNotEmpty
                ? paymentsList
                : (amountPaid > 0
                    ? [
                        {
                          'amount': amountPaid,
                          'paymentMethod': inv['paymentMethod'] ?? 'cash',
                          'createdAt': inv['createdAt'] ?? inv['date'],
                        }
                      ]
                    : []);

            if (history.isEmpty) return const SizedBox();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment History',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...history.map((p) {
                        final pAmt = double.tryParse((p['amount'] ?? 0).toString()) ?? 0.0;
                        final pMethod = (p['paymentMethod'] ?? p['method'] ?? 'cash').toString();
                        String pDate = dateStr;
                        if (p['createdAt'] != null || p['date'] != null) {
                          final dt = DateTime.tryParse((p['createdAt'] ?? p['date']).toString());
                          if (dt != null) {
                            const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                            pDate = '${months[dt.month]} ${dt.day.toString().padLeft(2, '0')}';
                          }
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '₹${pAmt.toStringAsFixed(0)} ($pMethod)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF2563EB),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                pDate,
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            );
          }),

          // Row 5: Fully Paid Banner (if fully paid)
          if (due <= 0 || isPaid) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.check_circle, color: Color(0xFF10B981), size: 18),
                SizedBox(width: 6),
                Text(
                  'Fully Paid',
                  style: TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],

          // Row 6: Quick Add Payment (if due > 0)
          if (due > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      controller: _getAmountController(invId, due),
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'Amount',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _getPaymentMethod(invId),
                      style: const TextStyle(fontSize: 12, color: Colors.black87),
                      items: ['Cash', 'UPI', 'Card', 'Online'].map((m) {
                        return DropdownMenuItem(value: m, child: Text(m));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _paymentMethods[invId] = val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () => _recordPayment(invId, amountPaid, total, ctrl),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(60, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Add', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _metricCol(String label, String value, Color valColor) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: valColor),
        ),
      ],
    );
  }
}
