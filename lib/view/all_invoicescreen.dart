import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/all_invoicecontroller.dart';
import 'package:salon_app/model/all_invoice_model.dart';
import 'package:salon_app/services/pdf_export_service.dart';
import 'package:salon_app/view/client_info.dart';
import 'package:url_launcher/url_launcher.dart';

class AllInvoicesView extends StatefulWidget {
  const AllInvoicesView({super.key});

  @override
  State<AllInvoicesView> createState() => _AllInvoicesViewState();
}

class _AllInvoicesViewState extends State<AllInvoicesView> {
  bool _clientDropdownOpen = false;
  bool _monthDropdownOpen = false;
  bool _yearDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvoiceController>().fetchInvoices();
    });
  }

  Future<void> _launchPhone(String phone) async {
    if (phone.trim().isEmpty) return;
    final uri = Uri.parse('tel:${phone.trim()}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchSms(String phone) async {
    if (phone.trim().isEmpty) return;
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final waUri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(waUri)) {
      await launchUrl(waUri, mode: LaunchMode.externalApplication);
    } else {
      final smsUri = Uri.parse('sms:${phone.trim()}');
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      }
    }
  }

  Future<void> _pickDateRange(InvoiceController ctrl) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7C3AED),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      ctrl.setCustomDateRange(picked);
    }
  }

  // ── EXPORT PDF PREVIEW MODAL SHEET ──
  void _showPdfPreviewSheet(InvoiceController invoiceCtrl) {
    final invoices = invoiceCtrl.invoices;
    final double totalRev = invoices.fold(0.0, (sum, i) => sum + i.total);
    final double totalPaid = invoices.fold(0.0, (sum, i) => sum + i.amountPaid);
    final double totalDue = invoices.fold(0.0, (sum, i) => sum + i.amountDue);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.picture_as_pdf, color: Color(0xFFDC2626), size: 22),
                      SizedBox(width: 6),
                      Text(
                        'PDF Export Preview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 6),

              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BEAUTYLEAP SALON',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF7C3AED),
                                  ),
                                ),
                                Text(
                                  'Official Revenue & Invoice Report',
                                  style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                                style: const TextStyle(fontSize: 10, color: Color(0xFF475569), fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),
                        const Divider(thickness: 1, color: Color(0xFFCBD5E1)),
                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _pdfStatTile('Invoices', '${invoices.length}'),
                              _pdfStatTile('Revenue', '₹${totalRev.toStringAsFixed(0)}'),
                              _pdfStatTile('Paid', '₹${totalPaid.toStringAsFixed(0)}'),
                              _pdfStatTile('Due', '₹${totalDue.toStringAsFixed(0)}'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          color: const Color(0xFF7C3AED),
                          child: const Row(
                            children: [
                              Expanded(flex: 3, child: Text('Invoice #', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                              Expanded(flex: 4, child: Text('Client', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                              Expanded(flex: 3, child: Text('Date', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                              Expanded(flex: 2, child: Text('Status', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                              Expanded(flex: 3, child: Text('Amount', textAlign: TextAlign.right, style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ),

                        if (invoices.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: Text('No invoice data to display', style: TextStyle(color: Colors.grey, fontSize: 11)),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: invoices.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
                            itemBuilder: (context, idx) {
                              final inv = invoices[idx];
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(flex: 3, child: Text('#${inv.invoiceNumber}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
                                    Expanded(flex: 4, child: Text(inv.client.name.isNotEmpty ? inv.client.name : 'Client', style: const TextStyle(fontSize: 9), overflow: TextOverflow.ellipsis)),
                                    Expanded(flex: 3, child: Text(inv.displayDate, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)))),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        inv.displayStatus,
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: inv.paymentStatus.toLowerCase() == 'paid' ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                                        ),
                                      ),
                                    ),
                                    Expanded(flex: 3, child: Text('₹${inv.total.toStringAsFixed(0)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
                                  ],
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.close, size: 15, color: Color(0xFF475569)),
                      label: const Text('Close', style: TextStyle(color: Color(0xFF475569), fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        PdfExportService.generateAndDownloadPdf(invoices);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.download, color: Colors.white, size: 16),
                      label: const Text('Download PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pdfStatTile(String title, String val) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8B5CF6),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterHeaderCard(),
            Expanded(
              child: Consumer<InvoiceController>(
                builder: (context, invoiceCtrl, _) {
                  if (invoiceCtrl.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (invoiceCtrl.error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.white70, size: 36),
                          const SizedBox(height: 4),
                          Text(
                            invoiceCtrl.error!,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: invoiceCtrl.refresh,
                            child: const Text('Retry',
                                style: TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                        ],
                      ),
                    );
                  }

                  if (invoiceCtrl.invoices.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: invoiceCtrl.refresh,
                      color: const Color(0xFF7C3AED),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_long_outlined,
                                    size: 36,
                                    color: Colors.white.withOpacity(0.5)),
                                const SizedBox(height: 6),
                                Text(
                                  'No invoices found',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: invoiceCtrl.refresh,
                    color: const Color(0xFF7C3AED),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(8, 2, 8, 12),
                      itemCount: invoiceCtrl.invoices.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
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

  // ── FILTER HEADER CARD (Ultra-Compact Padding) ──
  Widget _buildFilterHeaderCard() {
    return Consumer<InvoiceController>(
      builder: (context, invoiceCtrl, _) {
        return Container(
          margin: const EdgeInsets.fromLTRB(8, 4, 8, 2),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF7C3AED).withOpacity(0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Row: Back + Title + Export PDF + Date Picker
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.chevron_left,
                                  color: Colors.white, size: 15),
                              SizedBox(width: 2),
                              Text('Back',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'All Invoices',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Export PDF Preview Button
                      GestureDetector(
                        onTap: () => _showPdfPreviewSheet(invoiceCtrl),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.picture_as_pdf,
                                  color: Colors.white, size: 12),
                              SizedBox(width: 3),
                              Text('Export PDF',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      // Date Picker Button (dd-mm-yyyy)
                      GestureDetector(
                        onTap: () => _pickDateRange(invoiceCtrl),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text(
                                invoiceCtrl.customDateRange == null
                                    ? 'dd-mm-yyyy'
                                    : '${invoiceCtrl.customDateRange!.start.day}/${invoiceCtrl.customDateRange!.start.month}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(width: 2),
                              const Icon(Icons.calendar_today_outlined,
                                  color: Colors.white, size: 10),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Filter by Date Chips
              const Text(
                'Filter by Date',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 3),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'All Dates',
                    'Today',
                    'This Week',
                    'This Month',
                    'This Year',
                    'Custom'
                  ].map((filter) {
                    final isActive = invoiceCtrl.dateFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: GestureDetector(
                        onTap: () {
                          if (filter == 'Custom') {
                            _pickDateRange(invoiceCtrl);
                          } else {
                            invoiceCtrl.setDateFilter(filter);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            filter,
                            style: TextStyle(
                              color: isActive
                                  ? const Color(0xFF6B21A8)
                                  : Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 4),

              // Filter by Payment Status Chips
              const Text(
                'Filter by Payment Status',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 3),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All Status', 'Pending', 'Partial', 'Paid']
                      .map((status) {
                    final isActive = invoiceCtrl.statusFilter == status;
                    return Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: GestureDetector(
                        onTap: () => invoiceCtrl.setStatusFilter(status),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white
                                : Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: isActive
                                  ? const Color(0xFF6B21A8)
                                  : Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 4),

              // Filter by Client Dropdown
              const Text(
                'Filter by Client',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 3),
              GestureDetector(
                onTap: () => setState(() {
                  _clientDropdownOpen = !_clientDropdownOpen;
                  _monthDropdownOpen = false;
                  _yearDropdownOpen = false;
                }),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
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
                            fontSize: 10,
                            fontWeight: FontWeight.w500),
                      ),
                      const Icon(Icons.keyboard_arrow_down,
                          color: Colors.white, size: 15),
                    ],
                  ),
                ),
              ),
              if (_clientDropdownOpen) ...[
                const SizedBox(height: 3),
                Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: [
                      ListTile(
                        dense: true,
                        title: const Text('All Clients',
                            style: TextStyle(fontSize: 10)),
                        selected: invoiceCtrl.clientFilter == 'All Clients',
                        onTap: () {
                          invoiceCtrl.setClientFilter('All Clients');
                          setState(() => _clientDropdownOpen = false);
                        },
                      ),
                      ...invoiceCtrl.uniqueClients.map(
                        (clientMap) => ListTile(
                          dense: true,
                          title: Text(clientMap['name']!,
                              style: const TextStyle(fontSize: 10)),
                          selected:
                              invoiceCtrl.clientFilter == clientMap['id'],
                          onTap: () {
                            invoiceCtrl.setClientFilter(clientMap['id']!);
                            setState(() => _clientDropdownOpen = false);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 4),

              // Filter by Month/Year Side-By-Side
              const Text(
                'Filter by Month/Year',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  // Month Dropdown
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _monthDropdownOpen = !_monthDropdownOpen;
                        _yearDropdownOpen = false;
                        _clientDropdownOpen = false;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              invoiceCtrl.monthFilter,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500),
                            ),
                            const Icon(Icons.keyboard_arrow_down,
                                color: Colors.white, size: 15),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Year Dropdown
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _yearDropdownOpen = !_yearDropdownOpen;
                        _monthDropdownOpen = false;
                        _clientDropdownOpen = false;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              invoiceCtrl.yearFilter,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500),
                            ),
                            const Icon(Icons.keyboard_arrow_down,
                                color: Colors.white, size: 15),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (_monthDropdownOpen) ...[
                const SizedBox(height: 3),
                Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: InvoiceController.monthNames
                        .map(
                          (m) => ListTile(
                            dense: true,
                            title: Text(m, style: const TextStyle(fontSize: 10)),
                            selected: invoiceCtrl.monthFilter == m,
                            onTap: () {
                              invoiceCtrl.setMonthFilter(m);
                              setState(() => _monthDropdownOpen = false);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],

              if (_yearDropdownOpen) ...[
                const SizedBox(height: 3),
                Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children: InvoiceController.yearNames
                        .map(
                          (y) => ListTile(
                            dense: true,
                            title: Text(y, style: const TextStyle(fontSize: 10)),
                            selected: invoiceCtrl.yearFilter == y,
                            onTap: () {
                              invoiceCtrl.setYearFilter(y);
                              setState(() => _yearDropdownOpen = false);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _openClientInfo(String clientId) {
    if (clientId.trim().isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClientInfoScreen(clientId: clientId),
        ),
      );
    }
  }

  // ── INVOICE CARD (Ultra-Compact Padding) ──
  Widget _buildInvoiceCard(
      InvoiceModel invoice, InvoiceController invoiceCtrl) {
    final bool isPaid = invoice.paymentStatus.toLowerCase() == 'paid';
    final bool isPending = invoice.paymentStatus.toLowerCase() == 'pending';
    final Color badgeBg = isPaid
        ? const Color(0xFF22C55E)
        : isPending
            ? const Color(0xFFF59E0B)
            : const Color(0xFFF97316);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF7E22CE).withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _openClientInfo(invoice.client.id),
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '#${invoice.invoiceNumber}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            invoice.displayStatus,
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${invoice.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          isPaid
                              ? 'Paid: ₹${invoice.amountPaid.toStringAsFixed(0)}'
                              : 'Due: ₹${invoice.amountDue.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 2),

                Text(
                  invoice.client.name.isNotEmpty ? invoice.client.name : 'Client',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  invoice.displayDate,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                if (invoice.client.phone.isNotEmpty)
                  Text(
                    invoice.client.phone,
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 4),
          Divider(color: Colors.white.withOpacity(0.15), height: 1),
          const SizedBox(height: 4),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _launchPhone(invoice.client.phone),
                    child: const Row(
                      children: [
                        Icon(Icons.call, size: 11, color: Colors.white),
                        SizedBox(width: 2),
                        Text('Call',
                            style: TextStyle(color: Colors.white, fontSize: 10)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _launchSms(invoice.client.phone),
                    child: const Row(
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 11, color: Colors.white),
                        SizedBox(width: 2),
                        Text('Message',
                            style: TextStyle(color: Colors.white, fontSize: 10)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _confirmDelete(invoice, invoiceCtrl),
                    child: const Row(
                      children: [
                        Icon(Icons.delete_outline,
                            size: 11, color: Colors.white),
                        SizedBox(width: 2),
                        Text('Delete',
                            style: TextStyle(color: Colors.white, fontSize: 10)),
                      ],
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _openClientInfo(invoice.client.id),
                child: Icon(Icons.chevron_right,
                    color: Colors.white.withOpacity(0.5), size: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(InvoiceModel invoice, InvoiceController invoiceCtrl) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Invoice',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to delete invoice #${invoice.invoiceNumber} for ${invoice.client.name}?\nThis action cannot be undone.',
          style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await invoiceCtrl.deleteInvoice(invoice.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
