import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../model/member_performance_model.dart';
import '../services/admin_agent_staff_service.dart';

class MemberPerformanceScreen extends StatefulWidget {
  final String userId;
  final String? memberName;

  const MemberPerformanceScreen({
    super.key,
    required this.userId,
    this.memberName,
  });

  @override
  State<MemberPerformanceScreen> createState() => _MemberPerformanceScreenState();
}

class _MemberPerformanceScreenState extends State<MemberPerformanceScreen> {
  final AdminAgentStaffService _service = AdminAgentStaffService();

  bool _isLoading = true;
  String? _error;
  MemberPerformanceModel? _performance;

  @override
  void initState() {
    super.initState();
    _loadPerformance();
  }

  Future<void> _loadPerformance() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _service.getMemberPerformance(widget.userId);
      if (mounted) {
        setState(() {
          _performance = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('LOAD MEMBER PERFORMANCE ERROR: $e');
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberName = _performance?.name ?? widget.memberName ?? 'Member';

    return Scaffold(
      backgroundColor: const Color(0xFF8947C5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Member Performance',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              memberName,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Performance',
            onPressed: _loadPerformance,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : _error != null
                ? _buildErrorView()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header info card with badges
                        _buildHeaderCard(),
                        const SizedBox(height: 16),

                        // Top Stat Cards
                        _buildStatCardsRow(),
                        const SizedBox(height: 16),

                        // Member Info Grid Box
                        _buildMemberInfoBox(),
                        const SizedBox(height: 16),

                        // Payment Types & Monthly Commission Side-by-Side Cards
                        _buildChartsRow(),
                        const SizedBox(height: 16),

                        // Monthly Commission Breakdown Table
                        _buildMonthlyCommissionTable(),
                        const SizedBox(height: 16),

                        // Collections List
                        _buildCollectionsCard(),
                        const SizedBox(height: 16),

                        // Referrals List
                        _buildReferralsCard(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              _error ?? 'Failed to load member performance',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF475569), fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8947C5)),
              onPressed: _loadPerformance,
              icon: const Icon(Icons.refresh, size: 18, color: Colors.white),
              label: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final member = _performance;
    if (member == null) return const SizedBox.shrink();

    final isCompany = member.role.toLowerCase().contains('company');
    final isSupport = member.role.toLowerCase().contains('support');

    final roleBg = isCompany
        ? const Color(0xFFFAF5FF)
        : (isSupport ? const Color(0xFFDCFCE7) : const Color(0xFFE0F2FE));
    final roleTextColor = isCompany
        ? const Color(0xFF8947C5)
        : (isSupport ? const Color(0xFF16A34A) : const Color(0xFF0284C7));
    final roleLabel = isCompany
        ? 'Company Agent'
        : (isSupport ? 'Support Team' : 'Salesperson');

    final isActive = member.status.toLowerCase() == 'active';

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
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFF3E8FF),
            child: Text(
              member.name.isNotEmpty ? member.name[0].toUpperCase() : 'M',
              style: const TextStyle(
                color: Color(0xFF8947C5),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name.isNotEmpty ? member.name : 'Team Member',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  member.email,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: roleBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              roleLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: roleTextColor,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isActive ? const Color(0xFF16A34A) : Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4 Top Stat Cards Row matching image
  Widget _buildStatCardsRow() {
    final member = _performance;
    if (member == null) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final card1 = _statCard(
          'Referrals',
          '${member.referralCount}',
          Icons.people_outline,
          const Color(0xFFF3E8FF),
          const Color(0xFF8947C5),
        );

        final card2 = _statCard(
          'Collections',
          '${member.collectionCount}',
          Icons.account_balance_wallet_outlined,
          const Color(0xFFDCFCE7),
          const Color(0xFF16A34A),
        );

        final card3 = _statCard(
          'Subscriptions',
          '${member.activatedSubscriptions}',
          Icons.card_membership_outlined,
          const Color(0xFFE0F2FE),
          const Color(0xFF0284C7),
        );

        final card4 = _statCard(
          'Commission',
          '₹${member.commission.toStringAsFixed(0)}',
          Icons.payments_outlined,
          const Color(0xFFFEF3C7),
          const Color(0xFFD97706),
        );

        if (isMobile) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 8),
                  Expanded(child: card2),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: card3),
                  const SizedBox(width: 8),
                  Expanded(child: card4),
                ],
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: card1),
            const SizedBox(width: 8),
            Expanded(child: card2),
            const SizedBox(width: 8),
            Expanded(child: card3),
            const SizedBox(width: 8),
            Expanded(child: card4),
          ],
        );
      },
    );
  }

  Widget _statCard(String title, String val, IconData icon, Color bg, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            val,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  // Member Info Card (Redesigned with Grid & Card Tiles)
  Widget _buildMemberInfoBox() {
    final member = _performance;
    if (member == null) return const SizedBox.shrink();

    final joinedStr = member.joined != null
        ? DateFormat('dd MMM yyyy').format(member.joined!)
        : '–';

    final infoItems = [
      _InfoItem(
        label: 'Name',
        val: member.name.isNotEmpty ? member.name : '–',
        icon: Icons.person_outline,
        iconBg: const Color(0xFFF3E8FF),
        iconColor: const Color(0xFF8947C5),
      ),
      _InfoItem(
        label: 'Phone',
        val: member.phone.isNotEmpty ? member.phone : '–',
        icon: Icons.phone_outlined,
        iconBg: const Color(0xFFDCFCE7),
        iconColor: const Color(0xFF16A34A),
      ),
      _InfoItem(
        label: 'Email',
        val: member.email.isNotEmpty ? member.email : '–',
        icon: Icons.mail_outline,
        iconBg: const Color(0xFFE0F2FE),
        iconColor: const Color(0xFF0284C7),
      ),
      _InfoItem(
        label: 'Referral Code',
        val: member.referralCode.isNotEmpty ? member.referralCode : '–',
        icon: Icons.confirmation_number_outlined,
        iconBg: const Color(0xFFFEF3C7),
        iconColor: const Color(0xFFD97706),
        isCopyable: member.referralCode.isNotEmpty,
      ),
      _InfoItem(
        label: 'Joined',
        val: joinedStr,
        icon: Icons.calendar_today_outlined,
        iconBg: const Color(0xFFF1F5F9),
        iconColor: const Color(0xFF64748B),
      ),
      _InfoItem(
        label: 'Commission Rate',
        val: '${member.commissionPercentage.toStringAsFixed(0)}%',
        icon: Icons.percent_outlined,
        iconBg: const Color(0xFFFEE2E2),
        iconColor: Colors.redAccent,
      ),
    ];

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
          const Row(
            children: [
              Icon(Icons.badge_outlined, size: 18, color: Color(0xFF8947C5)),
              SizedBox(width: 8),
              Text(
                'Member Info',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final isMobile = constraints.maxWidth < 600;
              final crossCount = isMobile ? 2 : 3;
              final childRatio = isMobile ? 2.3 : 3.0;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: infoItems.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossCount,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: childRatio,
                ),
                itemBuilder: (ctx, index) {
                  return _buildInfoTileCard(infoItems[index]);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTileCard(_InfoItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: item.iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, size: 16, color: item.iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.val,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    if (item.isCopyable)
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: item.val));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Referral code copied!'),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.only(left: 2),
                          child: Icon(Icons.copy_outlined, size: 12, color: Color(0xFF8947C5)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Payment Types & Monthly Commission Chart Container
  Widget _buildChartsRow() {
    final member = _performance;
    if (member == null) return const SizedBox.shrink();

    final paymentMap = member.paymentTypes;
    final cashCount = paymentMap['cash'] ?? 0;
    final onlineCount = paymentMap['online'] ?? 0;
    final totalPayments = cashCount + onlineCount;

    final cashPct = totalPayments > 0 ? (cashCount / totalPayments) : 0.0;
    final onlinePct = totalPayments > 0 ? (onlineCount / totalPayments) : 0.0;

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final paymentTypesCard = Container(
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
              const Row(
                children: [
                  Icon(Icons.donut_large_outlined, size: 18, color: Color(0xFF8947C5)),
                  SizedBox(width: 8),
                  Text(
                    'Payment Types',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 130,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Donut ring representation
                      SizedBox(
                        width: 86,
                        height: 86,
                        child: CustomPaint(
                          painter: DonutPainter(
                            cashPct: cashPct,
                            onlinePct: onlinePct,
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$totalPayments',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const Text(
                                  'Total',
                                  style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF8947C5), shape: BoxShape.circle)),
                                const SizedBox(width: 8),
                                Text(
                                  'Cash ($cashCount)',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF8947C5)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
                                const SizedBox(width: 8),
                                Text(
                                  'Online ($onlineCount)',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );

        final monthlyCommCard = Container(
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
              const Row(
                children: [
                  Icon(Icons.bar_chart_outlined, size: 18, color: Color(0xFF16A34A)),
                  SizedBox(width: 8),
                  Text(
                    'Monthly Commission',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 130,
                child: member.monthlyCommission.isEmpty
                    ? const Center(
                        child: Text('No monthly commission data', style: TextStyle(color: Color(0xFF94A3B8))),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: member.monthlyCommission.map((m) {
                          final maxComm = member.monthlyCommission.fold(
                            0.0,
                            (prev, item) => item.commission > prev ? item.commission : prev,
                          );
                          final heightPct = maxComm > 0 ? (m.commission / maxComm) : 0.5;

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '₹${m.commission.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 36,
                                height: (heightPct * 70).clamp(24, 70).toDouble(),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF34D399), Color(0xFF059669)],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                m.month,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );

        if (isMobile) {
          return Column(
            children: [
              paymentTypesCard,
              const SizedBox(height: 16),
              monthlyCommCard,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: paymentTypesCard),
            const SizedBox(width: 16),
            Expanded(child: monthlyCommCard),
          ],
        );
      },
    );
  }

  // Monthly Commission Table matching image section
  Widget _buildMonthlyCommissionTable() {
    final member = _performance;
    if (member == null || member.monthlyCommission.isEmpty) return const SizedBox.shrink();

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
          const Row(
            children: [
              Icon(Icons.table_chart_outlined, size: 18, color: Color(0xFF0284C7)),
              SizedBox(width: 8),
              Text(
                'Monthly Commission Breakdown',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Text(
                    'Month',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  ),
                ),
                Text(
                  'Commission (₹)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: member.monthlyCommission.length,
            separatorBuilder: (ctx, i) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
            itemBuilder: (ctx, i) {
              final item = member.monthlyCommission[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.month,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '₹${item.commission.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Collections Section Card matching image
  Widget _buildCollectionsCard() {
    final member = _performance;
    if (member == null) return const SizedBox.shrink();

    final payments = member.collectedPayments;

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
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, size: 18, color: Color(0xFF8947C5)),
              const SizedBox(width: 8),
              Text(
                'Collections (${payments.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Total: ₹${member.totalCollection.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0284C7),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (payments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('No collections recorded yet', style: TextStyle(color: Color(0xFF94A3B8))),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: payments.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final p = payments[i];
                final initial = p.clientName.isNotEmpty ? p.clientName[0].toUpperCase() : 'C';

                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFF0284C7),
                        child: Text(
                          initial,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.clientName,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            if (p.clientEmail.isNotEmpty)
                              Text(
                                '${p.clientEmail} • ₹${p.amount.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          p.paymentMethod.toUpperCase(),
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0284C7)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E8FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Sub',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF8947C5)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // Referrals Section Card matching image
  Widget _buildReferralsCard() {
    final member = _performance;
    if (member == null) return const SizedBox.shrink();

    final refs = member.referrals;
    final activeRefsCount = refs.where((r) => r.status.toLowerCase() == 'active').length;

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
          Row(
            children: [
              const Icon(Icons.group_outlined, size: 18, color: Color(0xFF8947C5)),
              const SizedBox(width: 8),
              Text(
                'Referrals (${refs.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$activeRefsCount active',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (refs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('No referrals recorded yet', style: TextStyle(color: Color(0xFF94A3B8))),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: refs.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final r = refs[i];
                final initial = r.name.isNotEmpty ? r.name[0].toUpperCase() : 'R';
                final isActive = r.status.toLowerCase() == 'active';

                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFF8947C5),
                        child: Text(
                          initial,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.name.isNotEmpty ? r.name : 'Referred User',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              '${r.email} ${r.referralCode.isNotEmpty ? "• ${r.referralCode}" : ""}',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isActive ? const Color(0xFF16A34A) : Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String val;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final bool isCopyable;

  _InfoItem({
    required this.label,
    required this.val,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.isCopyable = false,
  });
}

class DonutPainter extends CustomPainter {
  final double cashPct;
  final double onlinePct;

  DonutPainter({required this.cashPct, required this.onlinePct});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 14) / 2;
    const strokeWidth = 12.0;

    final bgPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, bgPaint);

    if (cashPct <= 0 && onlinePct <= 0) return;

    double startAngle = -3.14159 / 2;

    final cashPaint = Paint()
      ..color = const Color(0xFF8947C5)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    final onlinePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    final total = cashPct + onlinePct;
    if (total > 0) {
      final cashSweep = (cashPct / total) * 2 * 3.14159;
      final onlineSweep = (onlinePct / total) * 2 * 3.14159;

      if (cashSweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          cashSweep,
          false,
          cashPaint,
        );
        startAngle += cashSweep;
      }

      if (onlineSweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          onlineSweep,
          false,
          onlinePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
