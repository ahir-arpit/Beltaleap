import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../controller/subscription_payment_controller.dart';
import '../model/subscription_payment_model.dart';

class SubscriptionPaymentsScreen extends StatefulWidget {
  const SubscriptionPaymentsScreen({super.key});

  @override
  State<SubscriptionPaymentsScreen> createState() => _SubscriptionPaymentsScreenState();
}

class _SubscriptionPaymentsScreenState extends State<SubscriptionPaymentsScreen> {
  late final SubscriptionPaymentController _controller;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _statuses = ['all', 'completed', 'pending', 'failed', 'refunded'];

  @override
  void initState() {
    super.initState();
    _controller = SubscriptionPaymentController();
    _controller.addListener(_onControllerUpdate);
    _controller.fetchPayments();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _searchController.dispose();
    super.dispose();
  }

  void _exportPayments() {
    final payments = _controller.payments;
    if (payments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No payments available to export')),
      );
      return;
    }

    final StringBuffer csv = StringBuffer();
    csv.writeln('Owner Name,Owner Email,Amount,Discount,Coupon,Status,Date');
    for (final p in payments) {
      final name = p.owner?.name ?? 'Unknown';
      final email = p.owner?.email ?? '';
      final dateStr = p.createdAt != null ? DateFormat('yyyy-MM-dd').format(p.createdAt!) : '';
      csv.writeln('"$name","$email",${p.amount},${p.discount},"${p.coupon ?? '-'}","${p.status}","$dateStr"');
    }

    Clipboard.setData(ClipboardData(text: csv.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${payments.length} payments to CSV clipboard!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF8947C5),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8947C5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Subscription Payments',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Data',
            onPressed: () => _controller.fetchPayments(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card with Title & Export Button
              _buildHeaderCard(),
              const SizedBox(height: 16),

              // Summary Cards (Total Revenue, Total Discount, Total Profit)
              _buildSummaryRow(),
              const SizedBox(height: 16),

              // Status Filter Pills Bar
              _buildStatusFilterBar(),
              const SizedBox(height: 16),

              // Search & Filter Bar
              _buildSearchBar(),
              const SizedBox(height: 16),

              // Payments Table / List Container
              _buildPaymentsContainer(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.payment_outlined, color: Color(0xFF8947C5), size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subscription Payments',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'View all subscription payment transactions',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8947C5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: _exportPayments,
            icon: const Icon(Icons.download_outlined, size: 16),
            label: const Text('Export', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final card1 = _summaryCard(
          title: 'Total Revenue',
          value: _controller.totalRevenue,
          icon: Icons.attach_money_outlined,
          iconBg: const Color(0xFFDCFCE7),
          iconColor: const Color(0xFF16A34A),
          textColor: const Color(0xFF0F172A),
        );

        final card2 = _summaryCard(
          title: 'Total Discount',
          value: _controller.totalDiscount,
          icon: Icons.local_offer_outlined,
          iconBg: const Color(0xFFF3E8FF),
          iconColor: const Color(0xFF8947C5),
          textColor: const Color(0xFF8947C5),
        );

        final card3 = _summaryCard(
          title: 'Total Profit',
          value: _controller.totalProfit,
          icon: Icons.trending_up_outlined,
          iconBg: const Color(0xFFE0F2FE),
          iconColor: const Color(0xFF0284C7),
          textColor: const Color(0xFF0284C7),
        );

        if (isMobile) {
          return Column(
            children: [
              card1,
              const SizedBox(height: 10),
              card2,
              const SizedBox(height: 10),
              card3,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: card1),
            const SizedBox(width: 12),
            Expanded(child: card2),
            const SizedBox(width: 12),
            Expanded(child: card3),
          ],
        );
      },
    );
  }

  Widget _summaryCard({
    required String title,
    required double value,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required Color textColor,
  }) {
    final formattedVal = NumberFormat('#,##,###').format(value.toInt());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              Text(
                '₹$formattedVal',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilterBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _statuses.map((status) {
            final isSelected = _controller.selectedStatus.toLowerCase() == status.toLowerCase();
            final label = status[0].toUpperCase() + status.substring(1);

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => _controller.changeStatus(status: status),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF8947C5) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => _controller.setSearchText(val),
        decoration: InputDecoration(
          icon: const Icon(Icons.search, color: Color(0xFF8947C5), size: 20),
          hintText: 'Search by owner name, email or coupon...',
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          border: InputBorder.none,
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18, color: Color(0xFF64748B)),
                  onPressed: () {
                    _searchController.clear();
                    _controller.setSearchText('');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildPaymentsContainer() {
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
          const Text(
            'Payment Transactions',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 14),

          if (_controller.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator(color: Color(0xFF8947C5))),
            )
          else if (_controller.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  _controller.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),
            )
          else if (_controller.payments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text('No subscription payments found', style: TextStyle(color: Color(0xFF94A3B8))),
              ),
            )
          else
            LayoutBuilder(
              builder: (ctx, constraints) {
                final isWide = constraints.maxWidth > 700;
                if (isWide) {
                  return _buildTableLayout(_controller.payments);
                }
                return _buildListLayout(_controller.payments);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildTableLayout(List<SubscriptionPayment> payments) {
    return Column(
      children: [
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Expanded(flex: 3, child: Text('OWNER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
              Expanded(flex: 2, child: Text('AMOUNT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
              Expanded(flex: 2, child: Text('DISCOUNT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
              Expanded(flex: 2, child: Text('COUPON', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
              Expanded(flex: 2, child: Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: payments.length,
          separatorBuilder: (ctx, i) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
          itemBuilder: (ctx, i) {
            return _buildTableRow(payments[i]);
          },
        ),
      ],
    );
  }

  Widget _buildTableRow(SubscriptionPayment p) {
    final name = p.owner?.name.isNotEmpty == true ? p.owner!.name : 'Unknown';
    final email = p.owner?.email ?? '';
    final initials = name.split(' ').map((e) => e.isNotEmpty ? e[0].toUpperCase() : '').take(2).join();
    final discountStr = p.discount > 0 ? '₹${p.discount.toStringAsFixed(0)}' : '₹0';
    final couponStr = (p.coupon != null && p.coupon!.isNotEmpty) ? p.coupon! : '-';
    final isCompleted = p.status.toLowerCase() == 'completed';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          // Owner
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFF8947C5),
                  child: Text(
                    initials.isNotEmpty ? initials : 'U',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      if (email.isNotEmpty)
                        Text(
                          email,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Amount
          Expanded(
            flex: 2,
            child: Text(
              '₹${p.amount.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
          ),
          // Discount
          Expanded(
            flex: 2,
            child: Text(
              discountStr,
              style: TextStyle(
                fontSize: 13,
                fontWeight: p.discount > 0 ? FontWeight.bold : FontWeight.normal,
                color: p.discount > 0 ? const Color(0xFF16A34A) : const Color(0xFF64748B),
              ),
            ),
          ),
          // Coupon
          Expanded(
            flex: 2,
            child: Text(
              couponStr,
              style: TextStyle(
                fontSize: 12,
                fontWeight: p.coupon != null ? FontWeight.bold : FontWeight.normal,
                color: p.coupon != null ? const Color(0xFF0F172A) : const Color(0xFF64748B),
              ),
            ),
          ),
          // Status
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  p.status[0].toUpperCase() + p.status.substring(1),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListLayout(List<SubscriptionPayment> payments) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: payments.length,
      separatorBuilder: (ctx, i) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final p = payments[i];
        final name = p.owner?.name.isNotEmpty == true ? p.owner!.name : 'Unknown';
        final email = p.owner?.email ?? '';
        final initials = name.split(' ').map((e) => e.isNotEmpty ? e[0].toUpperCase() : '').take(2).join();
        final isCompleted = p.status.toLowerCase() == 'completed';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF8947C5),
                child: Text(
                  initials.isNotEmpty ? initials : 'U',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '₹${p.amount.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        if (p.discount > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            'Disc: ₹${p.discount.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.bold),
                          ),
                        ],
                        if (p.coupon != null && p.coupon!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              p.coupon!,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8947C5)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  p.status[0].toUpperCase() + p.status.substring(1),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
