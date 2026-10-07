import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controller/employee_commission_controller.dart';
import '../model/employee_commission_model.dart';

class EmployeeCommissionScreen extends StatefulWidget {
  const EmployeeCommissionScreen({super.key});

  @override
  State<EmployeeCommissionScreen> createState() => _EmployeeCommissionScreenState();
}

class _EmployeeCommissionScreenState extends State<EmployeeCommissionScreen> {
  final Map<String, TextEditingController> _controllers = {};
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  TextEditingController _getController(String id, double initialValue) {
    if (!_controllers.containsKey(id)) {
      _controllers[id] = TextEditingController(
        text: initialValue > 0 ? initialValue.toStringAsFixed(0) : '0',
      );
    }
    return _controllers[id]!;
  }

  final currencyFormatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );

  String _formatCurrency(double val) {
    if (val == 0) return '₹0';
    if (val % 1 == 0) {
      return currencyFormatter.format(val);
    } else {
      final formatted = NumberFormat.currency(
        symbol: '₹',
        decimalDigits: 3,
        locale: 'en_IN',
      ).format(val);
      return formatted.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EmployeeCommissionController()..fetchEmployees(),
      child: Consumer<EmployeeCommissionController>(
        builder: (context, controller, child) {
          return Scaffold(
            backgroundColor: const Color(0xFF9333EA), // Matching purple theme
            body: SafeArea(
              child: RefreshIndicator(
                onRefresh: () => controller.fetchEmployees(),
                color: const Color(0xFF9333EA),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: controller.selectedDetail != null
                      ? _buildDetailView(context, controller, controller.selectedDetail!)
                      : _buildMainTableView(context, controller),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── MAIN VIEW ─────────────────────────────────────────────────────────────
  Widget _buildMainTableView(BuildContext context, EmployeeCommissionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Header Banner Card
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
                onTap: () {
                  if (controller.selectedDetail != null) {
                    controller.clearDetail();
                  } else {
                    Navigator.pop(context);
                  }
                },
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
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Employee Commission Management',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Summary Metric Cards (Web 2x2 Grid or 4 Row)
        _buildTopMetricsGrid(controller),
        const SizedBox(height: 16),

        // Main White Card Area
        Container(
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Employee Commission Settings (Current Month)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 14),

              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => controller.setSearchQuery(val),
                  decoration: InputDecoration(
                    icon: const Icon(Icons.search, color: Color(0xFF94A3B8), size: 18),
                    hintText: 'Search by name or email...',
                    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                    border: InputBorder.none,
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16, color: Color(0xFF64748B)),
                            onPressed: () {
                              _searchController.clear();
                              controller.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (controller.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF9333EA)),
                  ),
                )
              else if (controller.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      controller.errorMessage!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                    ),
                  ),
                )
              else if (controller.employees.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.people_outline, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No Employees Found',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isDesktop = constraints.maxWidth > 750;
                    if (isDesktop) {
                      return _buildDataTableLayout(context, controller);
                    }
                    return _buildCardListLayout(context, controller);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 4 TOP METRIC CARDS ───────────────────────────────────────────────────
  Widget _buildTopMetricsGrid(EmployeeCommissionController controller) {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final card1 = _metricCard(
          title: 'TOTAL EMPLOYEES',
          value: '${controller.totalEmployees}',
          textColor: const Color(0xFF0F172A),
        );

        final card2 = _metricCard(
          title: 'COMMISSION SET',
          value: '${controller.commissionSetCount}',
          textColor: const Color(0xFF9333EA),
        );

        final card3 = _metricCard(
          title: 'TOTAL COLLECTION',
          value: _formatCurrency(controller.totalCollection),
          textColor: const Color(0xFF0F172A),
        );

        final card4 = _metricCard(
          title: 'TOTAL COMMISSION',
          value: _formatCurrency(controller.totalCommission),
          textColor: const Color(0xFF16A34A),
        );

        if (isMobile) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 10),
                  Expanded(child: card2),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: card3),
                  const SizedBox(width: 10),
                  Expanded(child: card4),
                ],
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: card1),
            const SizedBox(width: 10),
            Expanded(child: card2),
            const SizedBox(width: 10),
            Expanded(child: card3),
            const SizedBox(width: 10),
            Expanded(child: card4),
          ],
        );
      },
    );
  }

  Widget _metricCard({
    required String title,
    required String value,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ── CARD LIST LAYOUT FOR MOBILE SCREENS (MATCHING SCREENSHOT 1 EXACTLY) ──
  Widget _buildCardListLayout(BuildContext context, EmployeeCommissionController controller) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.employees.length,
      separatorBuilder: (ctx, i) => const SizedBox(height: 14),
      itemBuilder: (ctx, i) {
        final emp = controller.employees[i];
        final inputCtrl = _getController(emp.id, emp.commissionPercentage);
        final isSaving = controller.isSaving(emp.id);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Name, Email & Role Pill Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          emp.name.isNotEmpty ? emp.name : 'Employee',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          emp.email,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  _buildRoleBadge(emp.role),
                ],
              ),
              const SizedBox(height: 14),

              // Middle: 2 Sub-boxes for Collection and Commission
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'COLLECTION',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatCurrency(emp.totalCollection),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'COMMISSION',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatCurrency(emp.commission),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A), // Green text
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Bottom Row: Input Box + Save Button + View Button
              Row(
                children: [
                  SizedBox(
                    width: 70,
                    height: 38,
                    child: TextField(
                      controller: inputCtrl,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF16A34A), width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  const Spacer(),

                  // Save Button (Bright Green)
                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            final val = double.tryParse(inputCtrl.text.trim()) ?? 0.0;
                            if (val < 0 || val > 100) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Percentage must be between 0 and 100%'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                              return;
                            }
                            final ok = await controller.updateCommission(
                              employeeId: emp.id,
                              commissionPercentage: val,
                            );
                            if (!context.mounted) return;
                            if (ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Commission updated for ${emp.name}!'),
                                  backgroundColor: const Color(0xFF16A34A),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Failed to update commission.'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E), // Green save button
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      minimumSize: const Size(0, 38),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: isSaving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Save', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  const SizedBox(width: 8),

                  // View Button (Purple)
                  ElevatedButton(
                    onPressed: () {
                      controller.fetchEmployeeDetail(emp.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9333EA), // Purple view button
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      minimumSize: const Size(0, 38),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('View', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ── DESKTOP DATA TABLE LAYOUT ───────────────────────────────────────────
  Widget _buildDataTableLayout(BuildContext context, EmployeeCommissionController controller) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 750),
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
          horizontalMargin: 12,
          columnSpacing: 16,
          headingTextStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF475569),
          ),
          columns: const [
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('Total Collection (₹)')),
            DataColumn(label: Text('Commission (₹)')),
            DataColumn(label: Text('Commission %')),
            DataColumn(label: Text('Action')),
            DataColumn(label: Text('Details')),
          ],
          rows: controller.employees.map((emp) {
            final inputCtrl = _getController(emp.id, emp.commissionPercentage);
            final isSaving = controller.isSaving(emp.id);

            return DataRow(
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        emp.name.isNotEmpty ? emp.name : 'Employee',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        emp.email,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                DataCell(_buildRoleBadge(emp.role)),
                DataCell(
                  Text(
                    _formatCurrency(emp.totalCollection),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    _formatCurrency(emp.commission),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 55,
                        height: 36,
                        child: TextField(
                          controller: inputCtrl,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final val = double.tryParse(inputCtrl.text.trim()) ?? 0.0;
                                final ok = await controller.updateCommission(
                                  employeeId: emp.id,
                                  commissionPercentage: val,
                                );
                                if (!context.mounted) return;
                                if (ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Commission updated for ${emp.name}!'),
                                      backgroundColor: const Color(0xFF16A34A),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    emp.commissionPercentage > 0
                        ? '${emp.commissionPercentage.toStringAsFixed(0)}%'
                        : 'Default (0%)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: emp.commissionPercentage > 0 ? const Color(0xFF16A34A) : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                DataCell(
                  ElevatedButton(
                    onPressed: () {
                      controller.fetchEmployeeDetail(emp.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9333EA),
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: const Text('View', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── DETAIL VIEW ───────────────────────────────────────────────────────────
  Widget _buildDetailView(
    BuildContext context,
    EmployeeCommissionController controller,
    EmployeeCommissionDetail detail,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Header Card with Back button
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
                onTap: () => controller.clearDetail(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Color(0xFF334155)),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.name.isNotEmpty ? detail.name : 'Employee Detail',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  Text(
                    detail.email,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3 Summary Cards
        Row(
          children: [
            Expanded(child: _buildSummaryCard('Total Collection', _formatCurrency(detail.totalCollection), const Color(0xFF0F172A))),
            const SizedBox(width: 8),
            Expanded(child: _buildSummaryCard('Total Commission', _formatCurrency(detail.totalCommission), const Color(0xFF16A34A))),
            const SizedBox(width: 8),
            Expanded(child: _buildSummaryCard('Commission Rate', '${detail.commissionRate % 1 == 0 ? detail.commissionRate.toInt() : detail.commissionRate}%', const Color(0xFF9333EA))),
          ],
        ),
        const SizedBox(height: 20),

        // Monthly Collections Accordion Section
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Monthly Collections',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 16),

              if (detail.monthlyCollections.isNotEmpty) ...[
                ...detail.monthlyCollections.map((group) => _buildMonthlyAccordionItem(context, group)),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 36, color: Colors.grey.shade300),
                      const SizedBox(height: 8),
                      const Text(
                        'No monthly collection entries found for this employee',
                        style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String val, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              val,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyAccordionItem(BuildContext context, MonthlyCollectionGroup group) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        childrenPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 360;
            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        group.month,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${group.entriesCount > 0 ? group.entriesCount : group.entries.length} entries',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        _formatCurrency(group.collection),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatCurrency(group.commission),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                      ),
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          group.month,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${group.entriesCount > 0 ? group.entriesCount : group.entries.length} entries',
                          style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatCurrency(group.collection),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(width: 6),
                Text(
                  _formatCurrency(group.commission),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                ),
              ],
            );
          },
        ),
        children: [
          if (group.entries.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 600),
                child: DataTable(
                  horizontalMargin: 16,
                  columnSpacing: 24,
                  headingTextStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  columns: const [
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Referral')),
                    DataColumn(label: Text('Amount (₹)')),
                    DataColumn(label: Text('Payment Type')),
                  ],
                  rows: group.entries.map((entry) {
                    return DataRow(
                      cells: [
                        DataCell(Text(entry.date, style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                        DataCell(Text(entry.referral, style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                        DataCell(Text(_formatCurrency(entry.amount), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)))),
                        DataCell(Text(entry.paymentType, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
                      ],
                    );
                  }).toList(),
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text('No monthly entries recorded', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    final normalized = role.toLowerCase().replaceAll(' ', '_');
    Color bg = const Color(0xFFFAF5FF);
    Color text = const Color(0xFF8947C5);
    String label = role.isNotEmpty ? role : 'Employee';

    if (normalized == 'salesperson') {
      bg = const Color(0xFFE0F2FE);
      text = const Color(0xFF0284C7);
      label = 'Salesperson';
    } else if (normalized == 'support_team') {
      bg = const Color(0xFFDCFCE7);
      text = const Color(0xFF16A34A);
      label = 'Support Team';
    } else if (normalized == 'company_agent' || normalized == 'agent') {
      bg = const Color(0xFFFAF5FF);
      text = const Color(0xFF8947C5);
      label = 'Company Agent';
    } else if (normalized == 'owner') {
      bg = const Color(0xFFF3E8FF);
      text = const Color(0xFF9333EA);
      label = 'Owner';
    } else if (normalized == 'manager') {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFFD97706);
      label = 'Manager';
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
}
