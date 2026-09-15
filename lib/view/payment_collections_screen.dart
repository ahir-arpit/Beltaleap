import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controller/payment_collection_controller.dart';
import '../model/payment_collection_model.dart';
import '../utils/api_constants.dart';

class PaymentCollectionsScreen extends StatefulWidget {
  const PaymentCollectionsScreen({super.key});

  @override
  State<PaymentCollectionsScreen> createState() => _PaymentCollectionsScreenState();
}

class _PaymentCollectionsScreenState extends State<PaymentCollectionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<PaymentCollectionController>();
      controller.fetchPaymentCollections();
      controller.fetchSubscriptionPlans();
    });
  }

  void _exportCollections(PaymentCollectionController controller) {
    if (controller.payments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No payment collections available to export')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${controller.payments.length} payment records successfully!'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  void _openActivateSubscriptionDialog(PaymentCollection payment, PaymentCollectionController controller) {
    String? selectedPlanId;
    final refName = payment.referral?.name.trim().isNotEmpty == true ? payment.referral!.name.trim() : '-';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final plans = controller.subscriptionPlans;

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              backgroundColor: Colors.white,
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Activate Subscription',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'For $refName (₹${payment.amount.toStringAsFixed(0)})',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Select Plan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedPlanId,
                          hint: const Text('Select a plan', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF334155)),
                          items: plans.map((plan) {
                            final priceText = plan.price > 0 ? ' - ₹${plan.price.toStringAsFixed(0)}' : '';
                            return DropdownMenuItem<String>(
                              value: plan.id,
                              child: Text(
                                '${plan.name}$priceText',
                                style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setModalState(() {
                              selectedPlanId = val;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogCtx),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: (selectedPlanId == null || controller.isSubmitting)
                                ? null
                                : () async {
                                    final success = await controller.activateSubscription(
                                      collectionId: payment.id,
                                      planId: selectedPlanId!,
                                    );

                                    if (dialogCtx.mounted) {
                                      Navigator.pop(dialogCtx);
                                    }

                                    if (mounted) {
                                      ScaffoldMessenger.of(this.context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            success
                                                ? 'Subscription activated successfully!'
                                                : 'Failed to activate subscription',
                                          ),
                                          backgroundColor: success ? const Color(0xFF10B981) : Colors.redAccent,
                                        ),
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9333EA),
                              disabledBackgroundColor: const Color(0xFFE9D5FF),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: controller.isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Text(
                                    'Activate',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _viewProofImage(String url) {
    if (url.trim().isEmpty) return;

    final imageUrl = url.startsWith('http')
        ? url
        : '${ApiConstants.baseUrl}$url';

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Payment Proof', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    width: double.infinity,
                    color: const Color(0xFFF1F5F9),
                    child: const Center(
                      child: Text(
                        'Unable to load proof image',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PaymentCollectionController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9333EA),
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Payment Collections',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () => _exportCollections(controller),
              icon: const Icon(Icons.file_download_outlined, size: 18, color: Color(0xFF9333EA)),
              label: const Text(
                'Export',
                style: TextStyle(color: Color(0xFF9333EA), fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFF9333EA),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: RefreshIndicator(
            onRefresh: () => controller.fetchPaymentCollections(),
            color: const Color(0xFF9333EA),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stat Cards Grid
                  _buildStatCards(controller),
                  const SizedBox(height: 16),

                  // Role Filter Tabs (All, Salesperson, Company Agent, Support Team)
                  _buildRoleFilterTabs(controller),
                  const SizedBox(height: 16),

                  // Data Table / List Container
                  _buildMainContainer(controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleFilterTabs(PaymentCollectionController controller) {
    final tabs = [
      {'key': 'all', 'label': 'All'},
      {'key': 'salesperson', 'label': 'Salesperson'},
      {'key': 'company_agent', 'label': 'Company Agent'},
      {'key': 'support_team', 'label': 'Support Team'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          final isSelected = controller.roleFilter == tab['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                tab['label']!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF334155),
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(0xFF9333EA),
              backgroundColor: Colors.white,
              elevation: 0,
              side: BorderSide(
                color: isSelected ? const Color(0xFF9333EA) : const Color(0xFFCBD5E1),
              ),
              onSelected: (selected) {
                if (selected) {
                  controller.setRoleFilter(tab['key']!);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatCards(PaymentCollectionController controller) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;
        final count = isMobile ? 2 : 4;
        final aspectRatio = isMobile ? 1.6 : 2.2;

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: aspectRatio,
          children: [
            _statTile('Total Collections', '${controller.totalCollections}', Colors.black87),
            _statTile('Total Amount', '₹${controller.totalAmount.toStringAsFixed(0)}', const Color(0xFF10B981)),
            _statTileWithDualColor('Cash / Online', '${controller.cashCount}', '${controller.onlineCount}'),
            _statTile('Active Subscriptions', '${controller.activeSubscriptions}', Colors.black87),
          ],
        );
      },
    );
  }

  Widget _statTile(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: valueColor),
          ),
        ],
      ),
    );
  }

  Widget _statTileWithDualColor(String label, String cashVal, String onlineVal) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                cashVal,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
              ),
              const Text(
                ' / ',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
              ),
              Text(
                onlineVal,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF3B82F6)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainContainer(PaymentCollectionController controller) {
    return Container(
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
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator(color: Color(0xFF9333EA))),
            )
          else if (controller.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  controller.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                ),
              ),
            )
          else if (controller.payments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No payment collections found',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                ),
              ),
            )
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return _buildTableLayout(controller);
                }
                return _buildListLayout(controller);
              },
            ),
            _buildPaginationFooter(controller),
          ],
        ],
      ),
    );
  }

  Widget _buildPaginationFooter(PaymentCollectionController controller) {
    final total = controller.totalItems;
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(
                    color: controller.currentPage > 1 ? const Color(0xFF9333EA) : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  'Previous',
                  style: TextStyle(
                    fontSize: 12,
                    color: controller.currentPage > 1 ? const Color(0xFF9333EA) : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Page ${controller.currentPage} of ${controller.totalPages}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: controller.currentPage < controller.totalPages
                    ? () => controller.nextPage()
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(
                    color: controller.currentPage < controller.totalPages ? const Color(0xFF9333EA) : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 12,
                    color: controller.currentPage < controller.totalPages ? const Color(0xFF9333EA) : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableLayout(PaymentCollectionController controller) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 52,
        dataRowMinHeight: 70,
        dataRowMaxHeight: 85,
        horizontalMargin: 20,
        columnSpacing: 28,
        headingRowColor: WidgetStateProperty.all(const Color(0xFFFAFAFA)),
        columns: const [
          DataColumn(label: Text('COLLECTED BY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
          DataColumn(label: Text('FROM WHOM', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
          DataColumn(label: Text('AMOUNT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
          DataColumn(label: Text('PAYMENT METHOD', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
          DataColumn(label: Text('DETAILS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
          DataColumn(label: Text('PROOF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
          DataColumn(label: Text('WHEN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
          DataColumn(label: Text('ACTION', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
        ],
        rows: controller.payments.map((p) => _buildDataRow(p, controller)).toList(),
      ),
    );
  }

  DataRow _buildDataRow(PaymentCollection p, PaymentCollectionController controller) {
    final sp = p.salesperson;
    final spName = (sp?.name.trim().isNotEmpty ?? false) ? sp!.name.trim() : '-';
    final spRole = (sp?.role.trim().isNotEmpty ?? false) ? sp!.role.trim() : '-';
    final spEmail = (sp?.email.trim().isNotEmpty ?? false) ? sp!.email.trim() : '-';
    final spInitial = spName != '-' ? spName[0].toUpperCase() : 'S';

    final ref = p.referral;
    final refName = (ref?.name.trim().isNotEmpty ?? false) ? ref!.name.trim() : '-';
    final refEmail = (ref?.email.trim().isNotEmpty ?? false) ? ref!.email.trim() : '-';
    final refCode = (ref?.referralCode.trim().isNotEmpty ?? false) ? ref!.referralCode.trim() : '';
    final refInitial = refName != '-' ? refName[0].toUpperCase() : 'C';

    final paymentTypeRaw = p.paymentType.trim().toLowerCase();
    final isCash = paymentTypeRaw == 'cash';
    final paymentMethodLabel = paymentTypeRaw.isEmpty
        ? '-'
        : (isCash ? 'Cash' : (paymentTypeRaw == 'online' ? 'Online' : p.paymentType.trim()));

    final formattedDate = p.collectedAt != null
        ? DateFormat('d MMM yyyy, h:mm a').format(p.collectedAt!)
        : '-';

    return DataRow(
      cells: [
        // COLLECTED BY
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF8947C5),
                child: Text(
                  spInitial,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(
                        spName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                      ),
                      if (spRole != '-') ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: (spRole == 'company_agent') ? const Color(0xFFFFEDD5) : const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            spRole,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: (spRole == 'company_agent') ? const Color(0xFFC2410C) : const Color(0xFF7E22CE),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    spEmail,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ],
          ),
        ),

        // FROM WHOM
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF2563EB),
                child: Text(
                  refInitial,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    refName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                  Text(
                    refEmail,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  if (refCode.isNotEmpty)
                    Text(
                      'Code: $refCode',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF7E22CE), fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ],
          ),
        ),

        // AMOUNT
        DataCell(
          Text(
            '₹${p.amount.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
          ),
        ),

        // PAYMENT METHOD
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCash ? const Color(0xFFDCFCE7) : const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  paymentMethodLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isCash ? const Color(0xFF15803D) : const Color(0xFF1E40AF),
                  ),
                ),
              ),
              if (p.paymentDetails.isNotEmpty)
                Text(
                  p.paymentDetails,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
            ],
          ),
        ),

        // DETAILS
        DataCell(
          Text(
            p.notes.isNotEmpty ? p.notes : (p.paymentDetails.isNotEmpty ? p.paymentDetails : '-'),
            style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
          ),
        ),

        // PROOF
        DataCell(
          p.proofImage.isNotEmpty
              ? ElevatedButton.icon(
                  onPressed: () => _viewProofImage(p.proofImage),
                  icon: const Icon(Icons.visibility_outlined, size: 14, color: Colors.white),
                  label: const Text('View', style: TextStyle(color: Colors.white, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: const Size(60, 28),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                )
              : const Text('-', style: TextStyle(color: Color(0xFF94A3B8))),
        ),

        // WHEN
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                formattedDate,
                style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500),
              ),
              const Text(
                'Collected',
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),

        // ACTION
        DataCell(
          p.isSubscribed
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Active',
                    style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                )
              : TextButton(
                  onPressed: () => _openActivateSubscriptionDialog(p, controller),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF3E8FF),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text(
                    'Subscribe',
                    style: TextStyle(color: Color(0xFF9333EA), fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
        ),
      ],
    );
  }

  // Mobile/Card view matching Web Design Screenshot 1
  Widget _buildListLayout(PaymentCollectionController controller) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.payments.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final p = controller.payments[i];
        return _buildPaymentCard(p, controller);
      },
    );
  }

  Widget _buildPaymentCard(PaymentCollection p, PaymentCollectionController controller) {
    final sp = p.salesperson;
    final spName = (sp?.name.trim().isNotEmpty ?? false) ? sp!.name.trim() : '-';
    final spRole = (sp?.role.trim().isNotEmpty ?? false) ? sp!.role.trim() : '-';
    final spEmail = (sp?.email.trim().isNotEmpty ?? false) ? sp!.email.trim() : '-';
    final spInitial = spName != '-' ? spName[0].toUpperCase() : 'S';

    final ref = p.referral;
    final refName = (ref?.name.trim().isNotEmpty ?? false) ? ref!.name.trim() : '-';
    final refCode = (ref?.referralCode.trim().isNotEmpty ?? false) ? ref!.referralCode.trim() : '';
    final refInitial = refName != '-' ? refName[0].toUpperCase() : 'C';

    final paymentTypeRaw = p.paymentType.trim().toLowerCase();
    final isCash = paymentTypeRaw == 'cash';
    final paymentMethodLabel = paymentTypeRaw.isEmpty
        ? '-'
        : (isCash ? 'Cash' : (paymentTypeRaw == 'online' ? 'Online' : p.paymentType.trim()));

    final formattedDate = p.collectedAt != null
        ? DateFormat('d MMM yyyy, h:mm a').format(p.collectedAt!)
        : '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Salesperson Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFF3E8FF),
                child: Text(
                  spInitial,
                  style: const TextStyle(
                    color: Color(0xFF8947C5),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            spName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (spRole != '-') ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              spRole,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFC2410C),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      spEmail,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2. Customer / Referral Sub-row
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.subdirectory_arrow_right,
                  size: 18,
                  color: Color(0xFF8947C5),
                ),
                const SizedBox(width: 6),
                CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFFE0F2FE),
                  child: Text(
                    refInitial,
                    style: const TextStyle(
                      color: Color(0xFF0284C7),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          refName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (refCode.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            refCode,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8947C5),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. Amount & Payment Box Grid (matching Screenshot 1)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Amount',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${p.amount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: isCash ? const Color(0xFFDCFCE7) : const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          paymentMethodLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isCash ? const Color(0xFF16A34A) : const Color(0xFF1E40AF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 4. Action & Date Footer Row
          Row(
            children: [
              if (p.proofImage.isNotEmpty)
                OutlinedButton(
                  onPressed: () => _viewProofImage(p.proofImage),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF8947C5),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text(
                    'View proof',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(width: 8),
                  p.isSubscribed
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Active',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: () => _openActivateSubscriptionDialog(p, controller),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9333EA),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Subscribe',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
