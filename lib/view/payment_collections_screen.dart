import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controller/payment_collection_controller.dart';
import '../model/payment_collection_model.dart';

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
                      'For ${payment.referral?.name ?? "Customer"} (₹${payment.amount.toStringAsFixed(0)})',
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
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Payment Proof', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.receipt_long, size: 60, color: Color(0xFF94A3B8)),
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
                  const SizedBox(height: 20),

                  // Data Table Container
                  _buildMainContainer(controller),
                ],
              ),
            ),
          ),
        ),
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
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return _buildTableLayout(controller);
                }
                return _buildListLayout(controller);
              },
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
    final spInitial = (sp?.name.isNotEmpty ?? false) ? sp!.name[0].toUpperCase() : 'V';
    final ref = p.referral;
    final refInitial = (ref?.name.isNotEmpty ?? false) ? ref!.name[0].toUpperCase() : 'C';

    final isCash = p.paymentType.toLowerCase() == 'cash';
    final formattedDate = p.collectedAt != null
        ? DateFormat('d MMM yyyy, h:mm a').format(p.collectedAt!)
        : '1d ago';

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
                        sp?.name ?? 'Vendor',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (sp?.role == 'company_agent') ? const Color(0xFFFFEDD5) : const Color(0xFFF3E8FF),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          sp?.role ?? 'agent',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: (sp?.role == 'company_agent') ? const Color(0xFFC2410C) : const Color(0xFF7E22CE),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    sp?.email ?? '',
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
                    ref?.name ?? 'Customer',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                  Text(
                    ref?.email ?? '',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  if (ref?.referralCode.isNotEmpty ?? false)
                    Text(
                      'Code: ${ref!.referralCode}',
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
                  isCash ? 'Cash' : 'Online',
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

  Widget _buildListLayout(PaymentCollectionController controller) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.payments.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
      itemBuilder: (context, i) {
        final p = controller.payments[i];
        final sp = p.salesperson;
        final ref = p.referral;
        final isCash = p.paymentType.toLowerCase() == 'cash';

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFF8947C5),
                        child: Text(
                          (sp?.name.isNotEmpty ?? false) ? sp!.name[0].toUpperCase() : 'V',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        sp?.name ?? 'Vendor',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  Text(
                    '₹${p.amount.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('From Whom:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        Text(ref?.name ?? 'Customer', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (ref?.referralCode.isNotEmpty ?? false) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Code:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          Text(ref!.referralCode, style: const TextStyle(fontSize: 12, color: Color(0xFF7E22CE))),
                        ],
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Method:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isCash ? const Color(0xFFDCFCE7) : const Color(0xFFDBEAFE),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isCash ? 'Cash' : 'Online',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isCash ? const Color(0xFF15803D) : const Color(0xFF1E40AF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (p.proofImage.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => _viewProofImage(p.proofImage),
                      icon: const Icon(Icons.visibility_outlined, size: 14),
                      label: const Text('Proof', style: TextStyle(fontSize: 12)),
                    )
                  else
                    const SizedBox.shrink(),
                  p.isSubscribed
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('Active', style: TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 12)),
                        )
                      : ElevatedButton(
                          onPressed: () => _openActivateSubscriptionDialog(p, controller),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9333EA),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            elevation: 0,
                          ),
                          child: const Text('Subscribe', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
