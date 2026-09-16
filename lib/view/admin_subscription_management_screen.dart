import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controller/admin_subscription_controller.dart';
import '../controller/subscription_audit_controller.dart';
import '../model/admin_subscription_model.dart';
import '../model/subscription_plan_model.dart';
import '../services/subscription_plan_service.dart';

class AdminSubscriptionManagementScreen extends StatefulWidget {
  final bool initialShowAuditLogs;

  const AdminSubscriptionManagementScreen({
    super.key,
    this.initialShowAuditLogs = false,
  });

  @override
  State<AdminSubscriptionManagementScreen> createState() =>
      _AdminSubscriptionManagementScreenState();
}

class _AdminSubscriptionManagementScreenState
    extends State<AdminSubscriptionManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SubscriptionAuditController>(
        context,
        listen: false,
      ).fetchAuditLogs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  final currencyFormatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );

  String _formatCurrency(double val) {
    if (val == 0) return '₹0';
    return currencyFormatter.format(val);
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    return DateFormat('dd MMM yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final ctrl = AdminSubscriptionController();
        ctrl.fetchUsers();
        if (widget.initialShowAuditLogs) {
          ctrl.toggleAuditLogsView(true);
        }
        return ctrl;
      },
      child: Consumer<AdminSubscriptionController>(
        builder: (context, controller, child) {
          return Scaffold(
            backgroundColor: const Color(0xFF9333EA), // Purple theme background
            body: SafeArea(
              child: RefreshIndicator(
                onRefresh: () => controller.fetchUsers(),
                color: const Color(0xFF9333EA),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: controller.selectedHistory != null
                      ? _buildSubscriptionHistoryView(
                          context,
                          controller,
                          controller.selectedHistory!,
                        )
                      : controller.showAuditLogs
                      ? _buildAuditLogsView(context, controller)
                      : _buildMainDashboardView(context, controller),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── MAIN DASHBOARD VIEW (SCREENSHOT 1) ───────────────────────────────────
  Widget _buildMainDashboardView(
    BuildContext context,
    AdminSubscriptionController controller,
  ) {
    final allCount = controller.rawUsers.length;
    final activeCount = controller.activeSubsCount;
    final expiredCount = controller.expiredSubsCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Header Card Banner with Back Arrow & Audit Log Button
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.arrow_back,
                    size: 22,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Subscription Management',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.refresh,
                  size: 20,
                  color: Color(0xFF9333EA),
                ),
                tooltip: 'Refresh Users',
                onPressed: () => controller.fetchUsers(),
              ),
              InkWell(
                onTap: () {
                  controller.toggleAuditLogsView(true);
                  Provider.of<SubscriptionAuditController>(
                    context,
                    listen: false,
                  ).fetchAuditLogs();
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history_toggle_off_rounded,
                        size: 16,
                        color: Color(0xFF9333EA),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Audit Logs',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. 5 Top Metrics Cards Row
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 750;
            if (isNarrow) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildMetricCard(
                      'Total Subs',
                      '$allCount',
                      Icons.person_outline,
                      const Color(0xFF8B5CF6),
                      const Color(0xFFF5F3FF),
                    ),
                    const SizedBox(width: 10),
                    _buildMetricCard(
                      'Active',
                      '$activeCount',
                      Icons.check_circle_outline,
                      const Color(0xFF16A34A),
                      const Color(0xFFDCFCE7),
                    ),
                    const SizedBox(width: 10),
                    _buildMetricCard(
                      'Expired',
                      '$expiredCount',
                      Icons.cancel_outlined,
                      const Color(0xFFDC2626),
                      const Color(0xFFFEE2E2),
                    ),
                    const SizedBox(width: 10),
                    _buildMetricCard(
                      'Expiring',
                      '${controller.expiringSubsCount}',
                      Icons.arrow_circle_down_outlined,
                      const Color(0xFFD97706),
                      const Color(0xFFFEF3C7),
                    ),
                    const SizedBox(width: 10),
                    _buildMetricCard(
                      'Revenue',
                      _formatCurrency(controller.totalRevenue),
                      Icons.mail_outline,
                      const Color(0xFF2563EB),
                      const Color(0xFFEFF6FF),
                    ),
                  ],
                ),
              );
            }
            return Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Total Subs',
                    '$allCount',
                    Icons.person_outline,
                    const Color(0xFF8B5CF6),
                    const Color(0xFFF5F3FF),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    'Active',
                    '$activeCount',
                    Icons.check_circle_outline,
                    const Color(0xFF16A34A),
                    const Color(0xFFDCFCE7),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    'Expired',
                    '$expiredCount',
                    Icons.cancel_outlined,
                    const Color(0xFFDC2626),
                    const Color(0xFFFEE2E2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    'Expiring',
                    '${controller.expiringSubsCount}',
                    Icons.arrow_circle_down_outlined,
                    const Color(0xFFD97706),
                    const Color(0xFFFEF3C7),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    'Revenue',
                    _formatCurrency(controller.totalRevenue),
                    Icons.mail_outline,
                    const Color(0xFF2563EB),
                    const Color(0xFFEFF6FF),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        // 3. Filter Tabs (Segmented Buttons matching Screenshot 1)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(context, controller, 'All', allCount),
              const SizedBox(width: 8),
              _buildFilterChip(context, controller, 'Active', activeCount),
              const SizedBox(width: 8),
              _buildFilterChip(context, controller, 'Expired', expiredCount),
              const SizedBox(width: 8),
              _buildFilterChip(context, controller, 'Pending', controller.pendingSubsCount),
              const SizedBox(width: 8),
              _buildFilterChip(context, controller, 'No Sub', controller.noSubCount),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4. Search Bar Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: Color(0xFF94A3B8), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => controller.setSearchQuery(val),
                  decoration: const InputDecoration(
                    hintText: 'Search by name, email or phone...',
                    hintStyle: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    controller.setSearchQuery('');
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 5. Bulk Selection Banner (If any selected)
        if (controller.selectedUserIds.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              children: [
                Text(
                  '${controller.selectedUserIds.length} users selected',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1D4ED8),
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () => _showAddExtraDaysDialog(
                    context,
                    controller,
                    isBulk: true,
                  ),
                  icon: const Icon(Icons.add, size: 14, color: Colors.white),
                  label: const Text(
                    'Add +30 Days to Selected',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: Color(0xFF1D4ED8),
                  ),
                  onPressed: () => controller.selectAllUsers(false),
                ),
              ],
            ),
          ),

        // 6. Main Data Table Container
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: controller.isLoading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF9333EA)),
                  ),
                )
              : controller.users.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_outlined,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No Subscription Users Found',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 950),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFFF8FAFC),
                          ),
                          horizontalMargin: 12,
                          columnSpacing: 16,
                          headingTextStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                          ),
                          columns: [
                            DataColumn(
                              label: Checkbox(
                                value:
                                    controller.selectedUserIds.length ==
                                        controller.users.length &&
                                    controller.users.isNotEmpty,
                                onChanged: (val) =>
                                    controller.selectAllUsers(val ?? false),
                                activeColor: const Color(0xFF9333EA),
                              ),
                            ),
                            const DataColumn(label: Text('USER')),
                            const DataColumn(label: Text('PLAN')),
                            const DataColumn(label: Text('AMOUNT')),
                            const DataColumn(label: Text('START DATE')),
                            const DataColumn(label: Text('END DATE')),
                            const DataColumn(label: Text('DAYS LEFT')),
                            const DataColumn(label: Text('STATUS')),
                            const DataColumn(label: Text('ACTION')),
                          ],
                          rows: controller.users.map((user) {
                            final isSelected = controller.selectedUserIds.contains(
                              user.userId,
                            );
                            final daysLeft = user.daysLeft;
                            final status = user.effectiveStatus;

                            return DataRow(
                              cells: [
                                // Checkbox
                                DataCell(
                                  Checkbox(
                                    value: isSelected,
                                    onChanged: (_) =>
                                        controller.toggleUserSelection(user.userId),
                                    activeColor: const Color(0xFF9333EA),
                                  ),
                                ),

                                // USER: Initials Chip + Name + Email
                                DataCell(
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: _getAvatarBgColor(
                                          user.name,
                                        ),
                                        child: Text(
                                          _getInitials(user.name),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            user.name,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          Text(
                                            user.email,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // PLAN
                                DataCell(
                                  Text(
                                    user.subscription?.plan ?? 'No Active Plan',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: user.subscription != null
                                          ? const Color(0xFF9333EA)
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),

                                // AMOUNT
                                DataCell(
                                  Text(
                                    user.subscription != null
                                        ? _formatCurrency(user.subscription!.amount)
                                        : '-',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ),

                                // START DATE
                                DataCell(
                                  Text(
                                    user.subscription?.startDate != null
                                        ? _formatDate(user.subscription!.startDate!)
                                        : '-',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),

                                // END DATE
                                DataCell(
                                  Text(
                                    user.subscription?.endDate != null
                                        ? _formatDate(user.subscription!.endDate!)
                                        : '-',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),

                                // DAYS LEFT
                                DataCell(
                                  Text(
                                    user.subscription != null ? '${daysLeft}d' : '-',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: daysLeft <= 0
                                          ? const Color(0xFFEF4444)
                                          : daysLeft <= 7
                                          ? const Color(0xFFF59E0B)
                                          : const Color(0xFF10B981),
                                    ),
                                  ),
                                ),

                                // STATUS BADGE
                                DataCell(_buildStatusBadge(status)),

                                // ACTION BUTTONS (Pause / Resume / +Days / History)
                                DataCell(
                                  !user.hasSubscription
                                      ? ElevatedButton(
                                          onPressed: () =>
                                              _showAddSubscriptionDialog(
                                                context,
                                                controller,
                                                user,
                                              ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF9333EA),
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            minimumSize: const Size(0, 28),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                          ),
                                          child: const Text(
                                            '+ Sub',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (status == 'paused')
                                              ElevatedButton(
                                                onPressed: () =>
                                                    _showResumeSubscriptionDialog(
                                                      context,
                                                      controller,
                                                      user,
                                                    ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(
                                                    0xFFDCFCE7,
                                                  ),
                                                  foregroundColor: const Color(
                                                    0xFF16A34A,
                                                  ),
                                                  elevation: 0,
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  minimumSize: const Size(0, 26),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(6),
                                                  ),
                                                ),
                                                child: const Text(
                                                  'Resume',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              )
                                            else
                                              ElevatedButton(
                                                onPressed: () =>
                                                    _showPauseSubscriptionDialog(
                                                      context,
                                                      controller,
                                                      user,
                                                    ),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(
                                                    0xFFFFEDD5,
                                                  ),
                                                  foregroundColor: const Color(
                                                    0xFFC2410C,
                                                  ),
                                                  elevation: 0,
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  minimumSize: const Size(0, 26),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(6),
                                                  ),
                                                ),
                                                child: const Text(
                                                  'Pause',
                                                  style: TextStyle(
                                                    color: Color(0xFFF97316),
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                            const SizedBox(width: 4),
                                            ElevatedButton(
                                              onPressed: () =>
                                                  _showAddExtraDaysDialog(
                                                    context,
                                                    controller,
                                                    user: user,
                                                  ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(
                                                  0xFFEFF6FF,
                                                ),
                                                foregroundColor: const Color(
                                                  0xFF2563EB,
                                                ),
                                                elevation: 0,
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                minimumSize: const Size(0, 26),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                              ),
                                              child: const Text(
                                                '+Days',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            InkWell(
                                              onTap: () {
                                                controller.fetchSubscriptionHistory(
                                                  user.userId,
                                                );
                                              },
                                              child: const Padding(
                                                padding: EdgeInsets.all(4.0),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.remove_red_eye_outlined,
                                                      size: 14,
                                                      color: Color(0xFF9333EA),
                                                    ),
                                                    SizedBox(width: 2),
                                                    Text(
                                                      'History',
                                                      style: TextStyle(
                                                        color: Color(0xFF9333EA),
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    _buildPaginationFooter(controller),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildPaginationFooter(AdminSubscriptionController controller) {
    final total = controller.allFilteredUsers.length;
    if (total == 0) return const SizedBox.shrink();

    final start = (controller.currentPage - 1) * controller.itemsPerPage + 1;
    final end = (controller.currentPage * controller.itemsPerPage).clamp(0, total);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                onPressed: controller.currentPage > 1
                    ? () => controller.prevPage()
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 32),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('Previous', style: TextStyle(fontSize: 12, color: Color(0xFF334155))),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${controller.currentPage} / ${controller.totalPages}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9333EA),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: controller.currentPage < controller.totalPages
                    ? () => controller.nextPage()
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 32),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('Next', style: TextStyle(fontSize: 12, color: Color(0xFF334155))),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── ADD SUBSCRIPTION MODAL DIALOG ──//
  void _showAddSubscriptionDialog(
    BuildContext context,
    AdminSubscriptionController controller,
    UserSubscription user,
  ) {
    SubscriptionPlan? selectedPlan;
    List<SubscriptionPlan> availablePlans = [];
    bool isLoadingPlans = true;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            if (isLoadingPlans && availablePlans.isEmpty) {
              SubscriptionPlanService()
                  .getPlans()
                  .then((plans) {
                    if (ctx.mounted) {
                      setState(() {
                        availablePlans = plans;
                        isLoadingPlans = false;
                      });
                    }
                  })
                  .catchError((_) {
                    if (ctx.mounted) {
                      setState(() {
                        isLoadingPlans = false;
                      });
                    }
                  });
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: Colors.white,
              titlePadding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: 4,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              actionsPadding: const EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: 20,
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add Subscription',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                      children: [
                        const TextSpan(text: 'Add subscription for '),
                        TextSpan(
                          text: user.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'Select Plan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF334155),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<SubscriptionPlan>(
                        hint: const Text(
                          'Choose a plan...',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        value: selectedPlan,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF0F172A),
                        ),
                        items: availablePlans.map((plan) {
                          final priceVal = plan.discountPrice > 0
                              ? plan.discountPrice
                              : plan.mrp;
                          final priceStr = priceVal > 0
                              ? priceVal.toInt().toString()
                              : '';
                          return DropdownMenuItem<SubscriptionPlan>(
                            value: plan,
                            child: Text(
                              '${plan.name} - ₹$priceStr',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedPlan = val;
                          });
                        },
                      ),
                    ),
                  ),
                  if (isLoadingPlans)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF9333EA),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Loading available plans...',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: selectedPlan == null
                      ? null
                      : () async {
                          Navigator.pop(ctx);
                          final ok = await controller.assignSubscriptionPlan(
                            userId: user.userId,
                            plan: selectedPlan!,
                          );
                          if (context.mounted) {
                            if (ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Subscription "${selectedPlan!.name}" added for ${user.name}!',
                                  ),
                                  backgroundColor: const Color(0xFF16A34A),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Failed to add subscription. Please try again.',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(
                      0xFF00C853,
                    ).withOpacity(0.5),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Add',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ── 7. PAUSE / RESUME SUBSCRIPTION MODAL DIALOGS ─────────────
  void _showPauseSubscriptionDialog(
    BuildContext context,
    AdminSubscriptionController controller,
    UserSubscription user,
  ) {
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Pause Subscription',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                children: [
                  const TextSpan(text: 'Pausing subscription for '),
                  TextSpan(
                    text: user.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Reason for pausing',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter reason for pausing this subscription...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF334155),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonCtrl.text.trim();
              Navigator.pop(ctx);
              final ok = await controller.pauseSubscription(
                user.userId,
                reason,
              );
              if (context.mounted && ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Subscription paused successfully'),
                    backgroundColor: Color(0xFFF97316),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF97316), // Bright Orange
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Pause',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showResumeSubscriptionDialog(
    BuildContext context,
    AdminSubscriptionController controller,
    UserSubscription user,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Resume Subscription',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          'Are you sure you want to resume subscription for ${user.name}?',
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF334155),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await controller.resumeSubscription(user.userId);
              if (context.mounted && ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Subscription resumed successfully'),
                    backgroundColor: Color(0xFF16A34A),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Resume',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ── 8. ADD EXTRA DAYS MODAL DIALOG (SCREENSHOT 4) ────────────────────────
  void _showAddExtraDaysDialog(
    BuildContext context,
    AdminSubscriptionController controller, {
    UserSubscription? user,
    bool isBulk = false,
  }) {
    final daysCtrl = TextEditingController(text: '30');
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Add Extra Days',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isBulk
                  ? 'Add days to ${controller.selectedUserIds.length} selected subscriptions'
                  : "Add days to ${user?.name}'s subscription",
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Days to add',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: daysCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter number of days...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Reason (optional)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: reasonCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Enter reason for adding extra days...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF334155),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final days = int.tryParse(daysCtrl.text.trim()) ?? 30;
              final reason = reasonCtrl.text.trim();
              Navigator.pop(ctx);

              if (isBulk) {
                final count = await controller.bulkAddExtraDays(
                  days: days,
                  reason: reason,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added $days days to $count users!'),
                      backgroundColor: const Color(0xFF2563EB),
                    ),
                  );
                }
              } else if (user != null) {
                final ok = await controller.addExtraDays(
                  userId: user.userId,
                  days: days,
                  reason: reason,
                );
                if (context.mounted && ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added $days days to ${user.name}!'),
                      backgroundColor: const Color(0xFF2563EB),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB), // Bright Blue
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Add Days',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ── 9. SUBSCRIPTION HISTORY SUB-VIEW (SCREENSHOT 2) ───────────────────────
  Widget _buildSubscriptionHistoryView(
    BuildContext context,
    AdminSubscriptionController controller,
    SubscriptionHistory history,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Header Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => controller.clearHistory(),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 16,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Subscription History',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    '${history.name} - ${history.subscriptions.length} subscriptions',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3 Summary Cards
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildHistorySummaryCard(
                  'Total Revenue',
                  _formatCurrency(history.totalRevenue),
                  Icons.attach_money,
                  const Color(0xFF16A34A),
                  const Color(0xFFDCFCE7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHistorySummaryCard(
                  'Total Discount',
                  _formatCurrency(history.totalDiscount),
                  Icons.local_offer_outlined,
                  const Color(0xFF9333EA),
                  const Color(0xFFF3E8FF),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildHistorySummaryCard(
                  'Total Profit',
                  _formatCurrency(history.totalProfit),
                  Icons.trending_up,
                  const Color(0xFF2563EB),
                  const Color(0xFFEFF6FF),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // History Data Table
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 700),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF8FAFC),
                ),
                headingTextStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64748B),
                ),
                columns: const [
                  DataColumn(label: Text('PLAN')),
                  DataColumn(label: Text('STATUS')),
                  DataColumn(label: Text('AMOUNT')),
                  DataColumn(label: Text('DISCOUNT')),
                  DataColumn(label: Text('COUPON')),
                  DataColumn(label: Text('START DATE')),
                  DataColumn(label: Text('END DATE')),
                ],
                rows: history.subscriptions.map((sub) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          sub.plan,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      DataCell(_buildStatusBadge(sub.status)),
                      DataCell(
                        Text(
                          _formatCurrency(sub.amount),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          sub.discount > 0
                              ? _formatCurrency(sub.discount)
                              : '-',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          sub.coupon,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          _formatDate(sub.startDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          _formatDate(sub.endDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── 10. AUDIT LOGS SUB-VIEW (SCREENSHOT 1) ───────────────────────────────
  Widget _buildAuditLogsView(
    BuildContext context,
    AdminSubscriptionController controller,
  ) {
    return Consumer<SubscriptionAuditController>(
      builder: (context, auditController, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      if (widget.initialShowAuditLogs) {
                        Navigator.pop(context);
                      } else {
                        controller.toggleAuditLogsView(false);
                      }
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 16,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Subscription Audit Logs',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Track all admin subscription actions',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.refresh,
                      size: 20,
                      color: Color(0xFF9333EA),
                    ),
                    onPressed: () => auditController.fetchAuditLogs(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Table Container
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action Filter Dropdown matching Screenshot 1
                  Container(
                    width: 160,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: auditController.selectedActionFilter,
                        isExpanded: true,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF0F172A),
                          fontWeight: FontWeight.bold,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text('All Actions'),
                          ),
                          DropdownMenuItem(
                            value: 'add_days',
                            child: Text('Add Extra Days'),
                          ),
                          DropdownMenuItem(
                            value: 'pause',
                            child: Text('Pause'),
                          ),
                          DropdownMenuItem(
                            value: 'resume',
                            child: Text('Resume'),
                          ),
                          DropdownMenuItem(
                            value: 'activate',
                            child: Text('Activate'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            auditController.setSelectedActionFilter(val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (auditController.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF9333EA),
                        ),
                      ),
                    )
                  else if (auditController.filteredLogs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          'No Audit Logs Found',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 850),
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(
                            const Color(0xFFF8FAFC),
                          ),
                          headingTextStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                          ),
                          columns: const [
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Admin')),
                            DataColumn(label: Text('Action')),
                            DataColumn(label: Text('Target User')),
                            DataColumn(label: Text('Details')),
                            DataColumn(label: Text('Status')),
                          ],
                          rows: auditController.filteredLogs.map((log) {
                            final dateStr = log.date != null
                                ? DateFormat(
                                    'dd MMM yyyy, HH:mm',
                                  ).format(log.date!)
                                : '-';

                            String displayAction = 'Add Extra Days';
                            final actLower = log.actionType.toLowerCase();
                            if (actLower.contains('pause')) {
                              displayAction = 'Pause';
                            } else if (actLower.contains('resume')) {
                              displayAction = 'Resume';
                            } else if (actLower.contains('activate')) {
                              displayAction = 'Activate';
                            } else if (log.actionType.isNotEmpty) {
                              displayAction = log.actionType;
                            }

                            final reasonStr = log.details.reason.isNotEmpty
                                ? log.details.reason
                                : 'No reason provided';

                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    dateStr,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        log.admin.name.isNotEmpty
                                            ? log.admin.name
                                            : 'Admin',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (log.admin.email.isNotEmpty)
                                        Text(
                                          log.admin.email,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3E8FF),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      displayAction,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF9333EA),
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        log.targetUser.name.isNotEmpty
                                            ? log.targetUser.name
                                            : 'User',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (log.targetUser.email.isNotEmpty)
                                        Text(
                                          log.targetUser.email,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (log.details.daysAdded > 0)
                                          Text(
                                            'Days: ${log.details.daysAdded}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        Text(
                                          'Reason: $reasonStr',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                        if (log.details.total.isNotEmpty)
                                          Text(
                                            'Total: ${log.details.total}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        if (log.details.success.isNotEmpty)
                                          Text(
                                            'Success: ${log.details.success}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF15803D),
                                            ),
                                          ),
                                        if (log.details.planName.isNotEmpty)
                                          Text(
                                            'Sub: ${log.details.planName}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDCFCE7),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      log.status.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF16A34A),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ── HELPER WIDGETS ────────────────────────────────────────────────────────
  Widget _buildMetricCard(
    String title,
    String val,
    IconData icon,
    Color color,
    Color bg,
  ) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                val,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    AdminSubscriptionController controller,
    String label,
    int count,
  ) {
    final isSelected = controller.selectedStatusFilter == label;
    return InkWell(
      onTap: () => controller.setStatusFilter(label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white
              : const Color(0xFFF1F5F9).withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? const Color(0xFF9333EA)
                : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildHistorySummaryCard(
    String title,
    String val,
    IconData icon,
    Color color,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              val,
              maxLines: 1,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final s = status.toLowerCase().trim();
    Color bg = const Color(0xFFDCFCE7);
    Color text = const Color(0xFF16A34A);
    String label = 'Active';

    if (s == 'paused') {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFFD97706);
      label = 'Paused';
    } else if (s == 'expired') {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFDC2626);
      label = 'Expired';
    } else if (s == 'pending') {
      bg = const Color(0xFFE0F2FE);
      text = const Color(0xFF0284C7);
      label = 'Pending';
    } else if (s == 'none' ||
        s == 'no_sub' ||
        s == 'no sub' ||
        s == 'null' ||
        s.isEmpty) {
      bg = const Color(0xFFF1F5F9);
      text = const Color(0xFF64748B);
      label = 'No Sub';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }

  Color _getAvatarBgColor(String name) {
    final colors = [
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF3B82F6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF6366F1),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
}
