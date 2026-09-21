import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../controller/subscription_payment_controller.dart';
import '../widgets/admin_bottom_navigation.dart';
import 'admin_dashboard_screen.dart';
import 'admin_users_screen.dart';
import 'admin_salons_screen.dart';

class SubscriptionPaymentsScreen extends StatefulWidget {
  const SubscriptionPaymentsScreen({super.key});

  @override
  State<SubscriptionPaymentsScreen> createState() => _SubscriptionPaymentsScreenState();
}

class _SubscriptionPaymentsScreenState extends State<SubscriptionPaymentsScreen> {
  late final SubscriptionPaymentController _controller;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _statuses = ['all', 'completed', 'pending', 'failed', 'refunded'];

  final List<int> _years = [2024, 2025, 2026, 2027];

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
    final payments = _controller.allFilteredPayments;
    if (payments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No payments available to export')),
      );
      return;
    }

    final StringBuffer csv = StringBuffer();
    csv.writeln('Owner Name,Owner Email,Plan,Amount,Discount,Coupon,Status,Date');
    for (final p in payments) {
      final name = p.owner.name.isNotEmpty ? p.owner.name : 'Unknown';
      final email = p.owner.email;
      final dateStr = DateFormat('yyyy-MM-dd').format(p.paymentDate);
      csv.writeln('"$name","$email","${p.plan}",${p.amount},${p.discount},"${p.coupon ?? '-'}","${p.status}","$dateStr"');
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
      extendBody: true,
      bottomNavigationBar: AdminBottomNav(
        selectedIndex: 3,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AdminSalonsScreen()),
            );
          }
        },
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Data',
            onPressed: () => _controller.fetchPayments(),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card with Title & Export Button
              _buildHeaderCard(),
              const SizedBox(height: 16),

              // Top Cards: Total Revenue, Total Discount, Total Profit
              _buildSummaryRow(),
              const SizedBox(height: 16),

              // Filter Section: Status Chips + Month & Year Selectors
              _buildFilterSection(),
              const SizedBox(height: 16),

              // Search Bar
              _buildSearchBar(),
              const SizedBox(height: 16),

              // Payments Transactions Container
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
                  'Payment Overview',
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
    final summary = _controller.summary;
    final rev = summary?.totalRevenue ?? _controller.totalRevenue;
    final disc = summary?.totalDiscount ?? _controller.totalDiscount;
    final prof = summary?.totalProfit ?? _controller.totalProfit;

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final card1 = _summaryCard(
          title: 'Total Revenue',
          value: rev,
          icon: Icons.attach_money_outlined,
          iconBg: const Color(0xFFDCFCE7),
          iconColor: const Color(0xFF16A34A),
          textColor: const Color(0xFF0F172A),
        );

        final card2 = _summaryCard(
          title: 'Total Discount',
          value: disc,
          icon: Icons.local_offer_outlined,
          iconBg: const Color(0xFFF3E8FF),
          iconColor: const Color(0xFF8947C5),
          textColor: const Color(0xFF8947C5),
        );

        final card3 = _summaryCard(
          title: 'Total Profit',
          value: prof,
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

  Widget _buildFilterSection() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Chips Bar
          SingleChildScrollView(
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
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 8),

          // Month and Year Dropdowns Row
          Row(
            children: [
              const Icon(Icons.filter_alt_outlined, size: 18, color: Color(0xFF64748B)),
              const SizedBox(width: 6),
              const Text(
                'Filter by Date:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
              ),
              const SizedBox(width: 12),

              // Month Selector
              Expanded(
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      isExpanded: true,
                      value: _controller.selectedMonth,
                      hint: const Text('All Months', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      icon: const Icon(Icons.arrow_drop_down, size: 20, color: Color(0xFF64748B)),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('All Months', style: TextStyle(fontSize: 12)),
                        ),
                        ...List.generate(12, (index) {
                          final m = index + 1;
                          final monthName = DateFormat('MMM').format(DateTime(2026, m));
                          return DropdownMenuItem<int?>(
                            value: m,
                            child: Text('$m - $monthName', style: const TextStyle(fontSize: 12)),
                          );
                        }),
                      ],
                      onChanged: (val) => _controller.changeMonth(val),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Year Selector
              Expanded(
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      isExpanded: true,
                      value: _controller.selectedYear,
                      hint: const Text('All Years', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      icon: const Icon(Icons.arrow_drop_down, size: 20, color: Color(0xFF64748B)),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('All Years', style: TextStyle(fontSize: 12)),
                        ),
                        ..._years.map(
                          (yr) => DropdownMenuItem<int?>(
                            value: yr,
                            child: Text('$yr', style: const TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                      onChanged: (val) => _controller.changeYear(val),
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
          else if (_controller.allFilteredPayments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text('No subscription payments found', style: TextStyle(color: Color(0xFF94A3B8))),
              ),
            )
          else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _controller.payments.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) {
                final payment = _controller.payments[i];
                return PaymentCard(
                  name: payment.owner.name.isNotEmpty ? payment.owner.name : 'Unknown User',
                  email: payment.owner.email.isNotEmpty ? payment.owner.email : 'No email',
                  status: payment.status,
                  amount: payment.amount,
                  discount: payment.discount,
                  coupon: payment.coupon,
                  plan: payment.plan,
                  paymentDate: payment.paymentDate,
                  fromCollection: payment.fromCollection,
                );
              },
            ),
            const SizedBox(height: 16),
            _buildPaginationFooter(),
          ],
        ],
      ),
    );
  }

  Widget _buildPaginationFooter() {
    final total = _controller.totalItems;
    if (total == 0) return const SizedBox.shrink();

    final start = (_controller.currentPage - 1) * _controller.itemsPerPage + 1;
    final end = (_controller.currentPage * _controller.itemsPerPage).clamp(0, total);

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
                onPressed: _controller.currentPage > 1
                    ? () => _controller.prevPage()
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(
                    color: _controller.currentPage > 1 ? const Color(0xFF8947C5) : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  'Previous',
                  style: TextStyle(
                    fontSize: 12,
                    color: _controller.currentPage > 1 ? const Color(0xFF8947C5) : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Page ${_controller.currentPage} of ${_controller.totalPages}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _controller.currentPage < _controller.totalPages
                    ? () => _controller.nextPage()
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(
                    color: _controller.currentPage < _controller.totalPages ? const Color(0xFF8947C5) : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 12,
                    color: _controller.currentPage < _controller.totalPages ? const Color(0xFF8947C5) : Colors.grey,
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

class PaymentCard extends StatelessWidget {
  final String name;
  final String email;
  final String status;
  final double amount;
  final double discount;
  final String? coupon;
  final String plan;
  final DateTime paymentDate;
  final bool fromCollection;

  const PaymentCard({
    super.key,
    required this.name,
    required this.email,
    required this.status,
    required this.amount,
    required this.discount,
    this.coupon,
    required this.plan,
    required this.paymentDate,
    this.fromCollection = false,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';
    final isCompleted = status.toLowerCase() == 'completed';
    final statusColor = isCompleted ? const Color(0xFF16A34A) : const Color(0xFFD97706);
    final statusBg = isCompleted ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7);
    final formattedDateTime = DateFormat('dd MMM yyyy, hh:mm a').format(paymentDate);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      color: const Color(0xFFF8FAFC),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF8947C5),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      if (plan.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Plan: $plan',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF8947C5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    title: 'AMOUNT',
                    value: '₹${amount.toStringAsFixed(0)}',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    title: 'DISCOUNT',
                    value: '₹${discount.toStringAsFixed(0)}',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    title: 'DATE & TIME',
                    value: formattedDateTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoItem(
                  title: 'COUPON',
                  value: coupon != null && coupon!.isNotEmpty ? coupon! : '-',
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: fromCollection ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: fromCollection ? const Color(0xFFBFDBFE) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        fromCollection ? Icons.receipt_long_outlined : Icons.account_balance_wallet_outlined,
                        size: 12,
                        color: fromCollection ? const Color(0xFF1D4ED8) : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        fromCollection ? 'From Collection' : 'Razorpay',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: fromCollection ? const Color(0xFF1D4ED8) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String title;
  final String value;

  const _InfoItem({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
