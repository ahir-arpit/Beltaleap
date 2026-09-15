import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/client_controller.dart';
import 'package:salon_app/controller/client_infocontroller.dart';
import 'package:salon_app/controller/service_controller.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/model/service_model.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';

class _InvoiceItem {
  final ServiceProductItem service; // from ServicesProductsController
  int quantity;

  _InvoiceItem({required this.service}) : quantity = 1;

  double get total => service.price * quantity;
}

class CreateInvoiceView extends StatefulWidget {
  final ClientModel? client;
  const CreateInvoiceView({super.key, this.client});

  @override
  State<CreateInvoiceView> createState() => _CreateInvoiceViewState();
}

class _CreateInvoiceViewState extends State<CreateInvoiceView> {
  // ── Local State ─────────────────────────────────────────────────────────────

  // STEP 1 / STEP 2 tab toggle
  bool _isExistingTab = true;

  // STEP 1: selected existing client
  ClientModel? _selectedClient;

  // STEP 2: new client inputs
  // ✅ ClientController.addClient() uses these values on generateInvoice
  final TextEditingController _clientNameCtrl = TextEditingController();
  final TextEditingController _clientPhoneCtrl = TextEditingController();

  // Search input for existing client tab
  // ✅ ClientController.setSearch(query) is called onChanged
  final TextEditingController _searchCtrl = TextEditingController();

  // Items added to invoice
  // ✅ Populated from ServicesProductsController.filteredItems
  final List<_InvoiceItem> _invoiceItems = [];

  // Discount
  final TextEditingController _discountCtrl = TextEditingController(text: '0');
  bool _isPercentDiscount = true; // true = %, false = ₹

  // GST
  final TextEditingController _gstCtrl = TextEditingController(text: '0');

  // Payment status — matches your API values
  String _paymentStatus = 'Pending';
  final TextEditingController _paidAmountCtrl = TextEditingController(
    text: '0',
  );

  bool _isSubmitting = false;

  // ── Computed Totals ──────────────────────────────────────────────────────────

  // Sum of all item prices × quantity
  double get _subtotal =>
      _invoiceItems.fold(0.0, (sum, item) => sum + item.total);

  // Discount amount
  double get _discountAmount {
    final val = double.tryParse(_discountCtrl.text) ?? 0;
    if (_isPercentDiscount) {
      return _subtotal * val / 100;
    }
    return val;
  }

  // GST on (subtotal - discount)
  double get _gstAmount {
    final gst = double.tryParse(_gstCtrl.text) ?? 0;
    return (_subtotal - _discountAmount) * gst / 100;
  }

  // Final total
  double get _totalAmount => _subtotal - _discountAmount + _gstAmount;

  // ✅ Enable Generate button only when:
  //    - Existing tab: a client is selected
  //    - New tab: name + phone filled
  //    - At least 1 item added
  bool get _canGenerate {
    final clientValid = _isExistingTab
        ? _selectedClient != null
        : _clientNameCtrl.text.trim().isNotEmpty &&
              _clientPhoneCtrl.text.trim().isNotEmpty;
    return clientValid && _invoiceItems.isNotEmpty && !_isSubmitting;
  }

  // ── Lifecycle ────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      _selectedClient = widget.client;
      _isExistingTab = true;
    }
    // ✅ ClientController.loadClients() — fetch existing clients on screen open
    // ✅ ServicesProductsController.fetchItems() — fetch services list
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientController>().loadClients();
      context.read<ServicesProductsController>().fetchItems();
      if (_selectedClient != null) {
        context.read<ClientInfoController>().loadInvoices(_selectedClient!.id);
      }
    });
  }

  @override
  void dispose() {
    _clientNameCtrl.dispose();
    _clientPhoneCtrl.dispose();
    _searchCtrl.dispose();
    _discountCtrl.dispose();
    _gstCtrl.dispose();
    _paidAmountCtrl.dispose();
    super.dispose();
  }

  void _validateDiscountInput() {
    final text = _discountCtrl.text.trim();
    if (text.isEmpty) return;

    final value = double.tryParse(text);
    if (value == null) return;

    if (value < 0) {
      _discountCtrl.text = '0';
      _discountCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _discountCtrl.text.length),
      );
      return;
    }

    if (_isPercentDiscount) {
      if (value > 100) {
        _discountCtrl.text = '100';
        _discountCtrl.selection = TextSelection.fromPosition(
          TextPosition(offset: _discountCtrl.text.length),
        );
      }
    } else {
      final maxAmount = _subtotal;
      if (value > maxAmount) {
        final capped = maxAmount.toStringAsFixed(
          maxAmount == maxAmount.roundToDouble() ? 0 : 2,
        );
        _discountCtrl.text = capped;
        _discountCtrl.selection = TextSelection.fromPosition(
          TextPosition(offset: _discountCtrl.text.length),
        );
      }
    }
  }

  void _validateGstInput() {
    final text = _gstCtrl.text.trim();
    if (text.isEmpty) return;

    final value = double.tryParse(text);
    if (value == null) return;

    if (value < 0) {
      _gstCtrl.text = '0';
      _gstCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _gstCtrl.text.length),
      );
    } else if (value > 100) {
      _gstCtrl.text = '100';
      _gstCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _gstCtrl.text.length),
      );
    }
  }

  bool _validateBeforeSubmit() {
    final discount = double.tryParse(_discountCtrl.text.trim()) ?? 0.0;
    final gst = double.tryParse(_gstCtrl.text.trim()) ?? 0.0;

    if (gst < 0 || gst > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GST must be between 0% and 100%'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    }

    if (_isPercentDiscount) {
      if (discount < 0 || discount > 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Discount must be between 0% and 100%'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return false;
      }
    } else {
      if (discount < 0 || discount > _subtotal) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Discount cannot be more than ₹${_subtotal.toStringAsFixed(0)}',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return false;
      }
    }

    return true;
  }

  Future<void> _generateInvoice() async {
    if (!_canGenerate || _isSubmitting) return;

    if (!_validateBeforeSubmit()) return;

    final user = context.read<AuthController>().user;
    if (user == null) return;
    final allowed = checkPermission(
      context: context,
      user: user,
      permission: AppPermissions.canBillClient,
      adminControl: AdminControls.canCreateInvoice,
      deniedMessage: 'You do not have permission to generate invoices',
      disabledMessage: 'Invoice generation has been disabled',
    );
    if (!allowed) return;

    setState(() => _isSubmitting = true);

    try {
      String clientId = '';
      if (_isExistingTab) {
        clientId = _selectedClient?.id ?? '';
      } else {
        // STEP 2: New Client — create client first via ClientController.addClient()
        await context.read<ClientController>().addClient(
          name: _clientNameCtrl.text.trim(),
          phone: _clientPhoneCtrl.text.trim(),
        );
        final clients = context.read<ClientController>().clients;
        if (clients.isNotEmpty) {
          clientId = clients.last.id;
        }
      }

      if (clientId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select or create a client first'),
          ),
        );
        return;
      }

      final statusStr = _paymentStatus
          .toLowerCase(); // 'paid' | 'partial' | 'pending'
      final gstVal = double.tryParse(_gstCtrl.text) ?? 0.0;
      final discountVal = double.tryParse(_discountCtrl.text) ?? 0.0;

      final Map<String, dynamic> body = {
        'client': clientId,
        'items': _invoiceItems.map((i) {
          final isShopProduct =
              i.service.type.toLowerCase().contains('shop') ||
              i.service.type.toLowerCase().contains('product');
          return {
            'service': i.service.id,
            'quantity': i.quantity,
            'type': isShopProduct ? 'shop-product' : 'service',
          };
        }).toList(),
        'discountType': _isPercentDiscount ? 'percentage' : 'fixed',
        'discountValue': discountVal,
        'paymentStatus': statusStr,
        'amountPaid': statusStr == 'paid'
            ? _totalAmount
            : (statusStr == 'partial'
                  ? (double.tryParse(_paidAmountCtrl.text) ?? 0.0)
                  : 0.0),
        'paymentMethod': 'cash',
        'gstRate': gstVal,
      };

      await ApiService.createInvoice(body);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invoice generated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        final errStr = e.toString().replaceFirst("Exception: ", "");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $errStr'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),

      // ✅ NO AppBar — top header removed as requested
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: 8,
            right: 8,
            top: 8,
            bottom: 100,
          ),
          child: Column(
            children: [
              // ── CARD 1: Select Client ──────────────────────────────────────
              _buildSelectClientCard(),

              const SizedBox(height: 12),

              // ── CARD 2: Items ──────────────────────────────────────────────
              _buildItemsCard(),

              const SizedBox(height: 12),

              // ── CARD 3: Discount + GST + Payment Status ────────────────────
              _buildDiscountGstCard(),

              const SizedBox(height: 12),

              // ── CARD 4: Bill Summary ───────────────────────────────────────
              _buildBillSummaryCard(),

              const SizedBox(height: 12),

              // ── CARD 5: Generate Invoice Button ────────────────────────────
              _buildGenerateButton(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CARD 1: Select Client — Purple gradient card
  // STEP 1 → Existing tab → search → pick from ClientController.clients
  // STEP 2 → New tab      → name + phone inputs
  // ============================================================
  Widget _buildSelectClientCard() {
    return Container(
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
          // Back + Title
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.chevron_left,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Create Invoice',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Text(
            'Select Client',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          // ── Tab Toggle: Existing | New Client ──────────────────────────────
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                // STEP 1: Existing Client Tab
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isExistingTab = true;
                        _selectedClient = null;
                        _searchCtrl.clear();
                      });
                      // ✅ ClientController.loadClients() — refresh list
                      context.read<ClientController>().loadClients();
                      // ✅ ClientController.setSearch('') — reset search
                      context.read<ClientController>().setSearch('');
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _isExistingTab
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Existing',
                        style: TextStyle(
                          color: _isExistingTab
                              ? const Color(0xFF6B21A8)
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),

                // STEP 2: New Client Tab
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isExistingTab = false;
                        _selectedClient = null;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !_isExistingTab
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'New Client',
                        style: TextStyle(
                          color: !_isExistingTab
                              ? const Color(0xFF6B21A8)
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ── STEP 1: Existing Client — Search + Results ─────────────────────
          if (_isExistingTab) ...[
            // Search input
            // ✅ ClientController.setSearch(query) → filters ClientController.clients
            _buildGlassInput(
              hint: 'Search client...',
              controller: _searchCtrl,
              onChanged: (val) {
                // ✅ ClientController: filters _filtered list by name/phone
                context.read<ClientController>().setSearch(val);
                setState(() {}); // rebuild to show results
              },
            ),

            // ✅ Show selected client chip + Payment Summary
            if (_selectedClient != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        // ✅ ClientModel.name + ClientModel.phone
                        '${_selectedClient!.name}${_selectedClient!.phone.isNotEmpty ? '  •  ${_selectedClient!.phone}' : ''}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _selectedClient = null),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white70,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _buildPaymentSummaryCard(_selectedClient!),
            ],

            // ✅ ClientController.clients — dropdown results while typing
            if (_searchCtrl.text.isNotEmpty && _selectedClient == null)
              Consumer<ClientController>(
                builder: (context, clientCtrl, _) {
                  if (clientCtrl.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  }

                  // ✅ ClientController.clients (filtered list via setSearch)
                  final results = clientCtrl.clients.take(5).toList();

                  if (results.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'No clients found',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    );
                  }

                  return Container(
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: results.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, color: Color(0xFFE5E7EB)),
                      itemBuilder: (context, i) {
                        final client = results[i]; // ✅ ClientModel
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: const Color(0xFFEDE9FE),
                            child: Text(
                              // ✅ ClientModel.name first letter
                              client.name.isNotEmpty
                                  ? client.name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Color(0xFF6B21A8),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          title: Text(
                            client.name, // ✅ ClientModel.name
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            client.phone, // ✅ ClientModel.phone
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          onTap: () {
                            // ✅ Select this ClientModel as invoice client
                            setState(() {
                              _selectedClient = client;
                              _searchCtrl.clear();
                              // ✅ ClientController.setSearch('') reset
                              context.read<ClientController>().setSearch('');
                            });
                          },
                        );
                      },
                    ),
                  );
                },
              ),
          ],

          // ── STEP 2: New Client — Name + Phone ─────────────────────────────
          // ✅ On generateInvoice → ClientController.addClient(name, phone)
          if (!_isExistingTab) ...[
            _buildGlassInput(
              hint: 'Client Name',
              controller: _clientNameCtrl,
              keyboardType: TextInputType.name,
              onChanged: (_) => setState(() {}), // refresh canGenerate
            ),
            const SizedBox(height: 8),
            _buildGlassInput(
              hint: 'Phone Number',
              controller: _clientPhoneCtrl,
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}), // refresh canGenerate
            ),
          ],
        ],
      ),
    );
  }

  // ── Payment Summary Box ──────────────────────────────────────────
  Widget _buildPaymentSummaryCard(ClientModel client) {
    return Consumer<ClientInfoController>(
      builder: (context, ctrl, _) {
        final invoices = ctrl.invoices;

        double totalBilled = 0.0;
        double totalPaid = 0.0;

        for (final inv in invoices) {
          final status = (inv['paymentStatus'] ?? inv['status'] ?? '')
              .toString()
              .toLowerCase();
          final tot =
              double.tryParse(
                (inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0)
                    .toString(),
              ) ??
              0.0;
          final paid =
              double.tryParse(
                (inv['amountPaid'] ?? (status == 'paid' ? tot : 0)).toString(),
              ) ??
              0.0;

          totalBilled += tot;
          totalPaid += paid;
        }

        final double pendingAmount = (totalBilled - totalPaid).clamp(
          0.0,
          double.infinity,
        );

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.monetization_on_outlined,
                    size: 16,
                    color: Color(0xFFB45309),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Payment Summary',
                    style: TextStyle(
                      color: Color(0xFFB45309),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Billed:',
                    style: TextStyle(fontSize: 12, color: Color(0xFFB45309)),
                  ),
                  Text(
                    '₹${totalBilled.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Paid:',
                    style: TextStyle(fontSize: 12, color: Color(0xFF16A34A)),
                  ),
                  Text(
                    '₹${totalPaid.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
              const Divider(height: 12, color: Color(0xFFFDE68A)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pending Amount:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  Text(
                    '₹${pendingAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFDC2626),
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

  // ============================================================
  // CARD 2: Items Card
  // Local _invoiceItems list holds selected items
  // ============================================================
  Widget _buildItemsCard() {
    return _buildWhiteCard(
      child: Column(
        children: [
          // Header: Items + Add button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Items',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              ElevatedButton.icon(
                onPressed:
                    _showAddItemSheet, // Fixed: removed the void and function definition
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add', style: TextStyle(fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Empty state or item list
          if (_invoiceItems.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 40,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No items added',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            // ✅ _invoiceItems → each holds a ServiceProductItem + quantity
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _invoiceItems.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Color(0xFFE5E7EB)),
              itemBuilder: (context, index) {
                final item = _invoiceItems[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      // Service name + category
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.service.name, // ✅ ServiceProductItem.name
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              item
                                  .service
                                  .category, // ✅ ServiceProductItem.category
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Quantity stepper
                      Row(
                        children: [
                          _qtyBtn(Icons.remove, () {
                            setState(() {
                              if (item.quantity > 1) {
                                item.quantity--;
                              } else {
                                // Remove item if qty reaches 0
                                _invoiceItems.removeAt(index);
                              }
                            });
                          }),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _qtyBtn(Icons.add, () {
                            setState(() => item.quantity++);
                          }),
                        ],
                      ),

                      const SizedBox(width: 12),

                      // Price × qty
                      Text(
                        // ✅ ServiceProductItem.price × quantity
                        '₹${item.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9333EA),
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Remove item
                      GestureDetector(
                        onTap: () =>
                            setState(() => _invoiceItems.removeAt(index)),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Color(0xFF9CA3AF),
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

  void _showAddItemSheet() {
    bool showCreateItem = false; // ✅ moved outside the builder (see fix above)

    // Local-only search box to filter the picker list by name/category.
    final TextEditingController itemSearchCtrl = TextEditingController();

    // Controllers for the "Create Custom Item" form fields (previously these
    // fields had no controllers at all, so their values could never be read).
    final TextEditingController newItemNameCtrl = TextEditingController();
    final TextEditingController newItemPriceCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * .85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  // Drag handle
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 6),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),

                  Expanded(
                    child: showCreateItem
                        ?
                          // ================= CREATE ITEM SCREEN =================
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  4,
                                  12,
                                  12,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => setSheetState(
                                            () => showCreateItem = false,
                                          ),
                                          child: Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3F4F6),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.arrow_back_ios,
                                              size: 14,
                                              color: Color(0xFF6B7280),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Text(
                                          "Custom Item",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1F2937),
                                          ),
                                        ),
                                      ],
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3F4F6),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 18,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    4,
                                    20,
                                    20,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Item Name *",
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF374151),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: newItemNameCtrl,
                                        style: const TextStyle(fontSize: 13),
                                        decoration: _inputDecoration(
                                          hint: "e.g., Hair Serum",
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        "Price (₹) *",
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF374151),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: newItemPriceCtrl,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        style: const TextStyle(fontSize: 13),
                                        decoration: _inputDecoration(hint: "0"),
                                      ),
                                      const SizedBox(height: 24),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 52,
                                        child: ElevatedButton.icon(
                                          onPressed: () {},
                                          icon: const Icon(
                                            Icons.check,
                                            size: 18,
                                          ),
                                          label: const Text(
                                            "Add & Use Item",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFFA855F7,
                                            ),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            elevation: 0,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        :
                          // ================= SELECT ITEMS SCREEN =================
                          Column(
                            children: [
                              // Header
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  4,
                                  12,
                                  12,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF3E8FF),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: const Icon(
                                            Icons.shopping_bag_outlined,
                                            color: Color(0xFF9333EA),
                                            size: 18,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        const Text(
                                          "Select Items",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1F2937),
                                          ),
                                        ),
                                      ],
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3F4F6),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 18,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Search box (local filter on top of filteredItems)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: TextField(
                                  controller: itemSearchCtrl,
                                  onChanged: (_) => setSheetState(() {}),
                                  style: const TextStyle(fontSize: 13),
                                  decoration: InputDecoration(
                                    hintText: "Search services...",
                                    hintStyle: const TextStyle(
                                      color: Color(0xFF9CA3AF),
                                      fontSize: 13,
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      size: 18,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF9FAFB),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE5E7EB),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFE5E7EB),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFA855F7),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // ✅ ServicesProductsController.filteredItems
                              Expanded(
                                child: Consumer<ServicesProductsController>(
                                  builder: (context, serviceCtrl, _) {
                                    if (serviceCtrl.isLoading) {
                                      return const Center(
                                        child: CircularProgressIndicator(
                                          color: Color(0xFFA855F7),
                                        ),
                                      );
                                    }

                                    final query = itemSearchCtrl.text
                                        .trim()
                                        .toLowerCase();

                                    final allFiltered = serviceCtrl
                                        .allItems
                                        .where((svc) {
                                          if (query.isEmpty) return true;
                                          return svc.name
                                                  .toLowerCase()
                                                  .contains(query) ||
                                              svc.category
                                                  .toLowerCase()
                                                  .contains(query);
                                        })
                                        .toList();

                                    final services = allFiltered
                                        .where(
                                          (i) =>
                                              i.type.toLowerCase() == 'service',
                                        )
                                        .toList();
                                    final products = allFiltered
                                        .where(
                                          (i) =>
                                              i.type.toLowerCase() ==
                                                  'product' ||
                                              i.type.toLowerCase() == 'package',
                                        )
                                        .toList();
                                    final shopProducts = allFiltered
                                        .where(
                                          (i) => i.type.toLowerCase() == 'shop',
                                        )
                                        .toList();

                                    Widget buildCard(ServiceProductItem svc) {
                                      _InvoiceItem? existing;
                                      for (final it in _invoiceItems) {
                                        if (it.service.id == svc.id) {
                                          existing = it;
                                          break;
                                        }
                                      }
                                      final addedQty = existing?.quantity ?? 0;
                                      final typeLower = svc.type.toLowerCase();
                                      final isShop = typeLower == 'shop';

                                      String typeLabel = 'Service';
                                      Color badgeBg = const Color(0xFF3B82F6);
                                      if (typeLower == 'product') {
                                        typeLabel = 'Product';
                                        badgeBg = const Color(0xFF10B981);
                                      } else if (typeLower == 'package') {
                                        typeLabel = 'Package';
                                        badgeBg = const Color(0xFF8B5CF6);
                                      } else if (isShop) {
                                        typeLabel = 'Shop';
                                        badgeBg = const Color(0xFF10B981);
                                      }

                                      final Color cardColor = isShop
                                          ? (addedQty > 0
                                                ? const Color(0xFFD1FAE5)
                                                : const Color(0xFFECFDF5))
                                          : (addedQty > 0
                                                ? const Color(0xFFFAF5FF)
                                                : const Color(0xFFF9FAFB));

                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        child: Material(
                                          color: cardColor,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            onTap: () {
                                              setState(() {
                                                _InvoiceItem? existingItem;
                                                for (final it
                                                    in _invoiceItems) {
                                                  if (it.service.id == svc.id) {
                                                    existingItem = it;
                                                    break;
                                                  }
                                                }
                                                if (existingItem != null) {
                                                  existingItem.quantity++;
                                                } else {
                                                  _invoiceItems.add(
                                                    _InvoiceItem(service: svc),
                                                  );
                                                }
                                              });
                                              Navigator.pop(context);
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Flexible(
                                                              child: Text(
                                                                svc.name,
                                                                style: const TextStyle(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: Color(
                                                                    0xFF1F2937,
                                                                  ),
                                                                ),
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 8,
                                                            ),
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical: 2,
                                                                  ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                    color:
                                                                        badgeBg,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          10,
                                                                        ),
                                                                  ),
                                                              child: Text(
                                                                typeLabel,
                                                                style: const TextStyle(
                                                                  fontSize: 10,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        Wrap(
                                                          spacing: 6,
                                                          runSpacing: 4,
                                                          crossAxisAlignment:
                                                              WrapCrossAlignment
                                                                  .center,
                                                          children: [
                                                            if (svc.badge !=
                                                                    null &&
                                                                svc
                                                                    .badge!
                                                                    .isNotEmpty)
                                                              Container(
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          6,
                                                                      vertical:
                                                                          2,
                                                                    ),
                                                                decoration: BoxDecoration(
                                                                  color: const Color(
                                                                    0xFFEF4444,
                                                                  ),
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        8,
                                                                      ),
                                                                ),
                                                                child: Text(
                                                                  svc.badge ==
                                                                          'most-booked'
                                                                      ? 'Most Booked'
                                                                      : svc.badge!,
                                                                  style: const TextStyle(
                                                                    fontSize:
                                                                        10,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                ),
                                                              ),
                                                            if (svc
                                                                    .category
                                                                    .isNotEmpty &&
                                                                svc.category
                                                                        .toLowerCase() !=
                                                                    'shop' &&
                                                                svc.category
                                                                        .toLowerCase() !=
                                                                    'other')
                                                              Text(
                                                                svc.category[0]
                                                                        .toUpperCase() +
                                                                    svc.category
                                                                        .substring(
                                                                          1,
                                                                        ),
                                                                style: const TextStyle(
                                                                  fontSize:
                                                                      11.5,
                                                                  color: Color(
                                                                    0xFF4B5563,
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if (addedQty > 0)
                                                    Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                            right: 8,
                                                          ),
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 4,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                          0xFF9333EA,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              20,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        'x$addedQty',
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                  Text(
                                                    '₹${svc.price.toStringAsFixed(0)}',
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF9333EA),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }

                                    return ListView(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        4,
                                        20,
                                        16,
                                      ),
                                      children: [
                                        // Create Custom Item Button
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed: () => setSheetState(
                                              () => showCreateItem = true,
                                            ),
                                            icon: const Icon(
                                              Icons.add,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                            label: const Text(
                                              "Create Custom Item",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFF8B5CF6,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 20),

                                        // SERVICES
                                        if (services.isNotEmpty) ...[
                                          const Text(
                                            "Services",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF374151),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          ...services.map((s) => buildCard(s)),
                                          const SizedBox(height: 12),
                                        ],

                                        // PRODUCTS
                                        if (products.isNotEmpty) ...[
                                          const Text(
                                            "Products",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF374151),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          ...products.map((p) => buildCard(p)),
                                          const SizedBox(height: 12),
                                        ],

                                        // SHOP PRODUCTS
                                        if (shopProducts.isNotEmpty) ...[
                                          const Text(
                                            "Shop Products",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF374151),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          ...shopProducts.map(
                                            (sp) => buildCard(sp),
                                          ),
                                          const SizedBox(height: 12),
                                        ],

                                        if (services.isEmpty &&
                                            products.isEmpty &&
                                            shopProducts.isEmpty)
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 32,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF9FAFB),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Column(
                                              children: [
                                                Icon(
                                                  Icons.search_off_rounded,
                                                  size: 36,
                                                  color: Colors.grey.shade300,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  query.isEmpty
                                                      ? "No items available"
                                                      : 'No matches for "$query"',
                                                  style: TextStyle(
                                                    color: Colors.grey.shade400,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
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

  // Quantity stepper button helper
  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 14, color: const Color(0xFF374151)),
      ),
    );
  }

  // ============================================================
  // CARD 3: Discount + GST + Payment Status
  // Local state: _isPercentDiscount, _discountCtrl, _gstCtrl, _paymentStatus
  // ============================================================
  Widget _buildDiscountGstCard() {
    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Discount ──────────────────────────────────────────────────────
          const Text(
            'Discount',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              // % / ₹ toggle
              Row(
                children: [
                  _discountTypeBtn('%', _isPercentDiscount, () {
                    setState(() {
                      _isPercentDiscount = true;
                      _validateDiscountInput();
                    });
                  }),
                  const SizedBox(width: 4),
                  _discountTypeBtn('₹', !_isPercentDiscount, () {
                    setState(() {
                      _isPercentDiscount = false;
                      _validateDiscountInput();
                    });
                  }),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _discountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) {
                    _validateDiscountInput();
                    setState(() {}); // recalc totals
                  },
                  decoration: _inputDecoration(hint: '0'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── GST ───────────────────────────────────────────────────────────
          const Text(
            'GST (%)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),

          TextField(
            controller: _gstCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) {
              _validateGstInput();
              setState(() {}); // recalc totals
            },
            decoration: _inputDecoration(hint: '0'),
            style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)),
          ),

          const SizedBox(height: 16),

          // ── Payment Status ─────────────────────────────────────────────────
          const Text(
            'Payment Status',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: ['Paid', 'Partial', 'Pending'].map((status) {
              final isSelected = _paymentStatus == status;
              final activeColor = status == 'Pending'
                  ? const Color(0xFFEF4444) // red
                  : (status == 'Partial'
                        ? const Color(0xFFEAB308) // gold/yellow
                        : const Color(0xFF9333EA)); // purple

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _paymentStatus = status;
                      if (status == 'Partial' &&
                          (_paidAmountCtrl.text == '0' ||
                              _paidAmountCtrl.text.isEmpty)) {
                        _paidAmountCtrl.text = (_totalAmount * 0.5)
                            .toStringAsFixed(0);
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(right: status != 'Pending' ? 6 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? activeColor : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      status,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF4B5563),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          if (_paymentStatus == 'Partial') ...[
            const SizedBox(height: 14),
            const Text(
              'Amount Paid',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _paidAmountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: 'Enter amount paid',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF9333EA),
                    width: 1.8,
                  ),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Remaining:',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4B5563),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '₹${((_totalAmount - (double.tryParse(_paidAmountCtrl.text) ?? 0.0)).clamp(0, double.infinity)).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEA580C),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // CARD 4: Bill Summary
  // All values computed from local _subtotal / _discountAmount /
  // _gstAmount / _totalAmount getters above
  // ============================================================
  Widget _buildBillSummaryCard() {
    return _buildWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bill Summary',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 12),

          _summaryRow('Subtotal', '₹${_subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _summaryRow(
            'Discount (${_isPercentDiscount ? _discountCtrl.text : ''}${_isPercentDiscount ? '%' : '₹${_discountCtrl.text}'})',
            '-₹${_discountAmount.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 6),
          _summaryRow(
            'GST (${_gstCtrl.text}%)',
            '₹${_gstAmount.toStringAsFixed(2)}',
          ),

          const Divider(height: 20, color: Color(0xFFE5E7EB)),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                '₹${_totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9333EA),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CARD 5: Generate Invoice Button
  // ✅ _canGenerate — true when client + items are valid
  // ✅ _generateInvoice() — calls ClientController.addClient() for new
  //    client then submits invoice via ApiService
  // ============================================================
  Widget _buildGenerateButton() {
    return _buildWhiteCard(
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _canGenerate ? _generateInvoice : null,
          icon: const Icon(Icons.check, size: 20),
          label: const Text(
            'Generate Invoice',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA855F7),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFA855F7).withOpacity(0.5),
            disabledForegroundColor: Colors.white70,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Widget _buildGlassInput({
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.white.withOpacity(0.6),
          fontSize: 13,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _discountTypeBtn(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFA855F7) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF6B7280),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildWhiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFA855F7), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}
