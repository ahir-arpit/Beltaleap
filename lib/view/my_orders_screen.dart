import 'package:flutter/material.dart';
import 'package:salon_app/model/order_model.dart';
import 'package:salon_app/services/order_service.dart';
import 'package:salon_app/view/order_detail_screen.dart';
import 'package:intl/intl.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final OrderService _orderService = OrderService();

  int _modeIndex =
      0; // 0 = Sales (Seller received orders), 1 = Purchases (Buyer orders)
  String _selectedStatus = 'All';

  final List<String> _statuses = [
    'All',
    'Pending',
    'Confirmed',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  List<ShopOrderModel> _orders = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders({String? status, int? modeIndex}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final currentMode = modeIndex ?? _modeIndex;
    final reqStatus = (status ?? _selectedStatus).toLowerCase();

    try {
      List<ShopOrderModel> result = [];
      if (currentMode == 0) {
        // Sales (Received Orders as Seller)
        result = await _orderService.getReceivedOrders(status: reqStatus);
      } else {
        // Purchases (My Orders as Buyer)
        result = await _orderService.getMyOrders(status: reqStatus);
      }
      if (mounted) {
        setState(() {
          _orders = result;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onModeChanged(int newIndex) {
    if (_modeIndex == newIndex) return;
    setState(() {
      _modeIndex = newIndex;
    });
    _fetchOrders(modeIndex: newIndex);
  }

  void _onStatusTabSelected(String status) {
    if (_selectedStatus == status) return;
    setState(() {
      _selectedStatus = status;
    });
    _fetchOrders(status: status);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8B5CF6),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar Header & Mode Selector & Filter Chips
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 12),
                  _buildModeSelector(),
                  const SizedBox(height: 12),
                  _buildStatusFilterRow(),
                ],
              ),
            ),

            // Content Area in White Container Box
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: _buildBody(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.chevron_left,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          '📋 Orders',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_orders.length}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelector() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.18),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          // Sales Tab
          Expanded(
            child: InkWell(
              onTap: () => _onModeChanged(0),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _modeIndex == 0 ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '🛒',
                      style: TextStyle(
                        fontSize: 13,
                        color: _modeIndex == 0
                            ? const Color(0xFF8B5CF6)
                            : Colors.white70,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Sales',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _modeIndex == 0
                            ? const Color(0xFF8B5CF6)
                            : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Purchases Tab
          Expanded(
            child: InkWell(
              onTap: () => _onModeChanged(1),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _modeIndex == 1 ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '🛍️',
                      style: TextStyle(
                        fontSize: 13,
                        color: _modeIndex == 1
                            ? const Color(0xFF8B5CF6)
                            : Colors.white70,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Purchases',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _modeIndex == 1
                            ? const Color(0xFF8B5CF6)
                            : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilterRow() {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final status = _statuses[index];
          final isSelected =
              _selectedStatus.toLowerCase() == status.toLowerCase();

          return InkWell(
            onTap: () => _onStatusTabSelected(status),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white
                    : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? const Color(0xFF8B5CF6) : Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
      );
    }

    if (_error != null && _orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _fetchOrders(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // EMPTY ORDERS STATE matching exact Web screenshot
    if (_orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3E8FF),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.assignment_outlined,
                    color: Color(0xFF8B5CF6),
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No orders found',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ORDERS LIST WITH STEPPER TIMELINE CARDS
    return RefreshIndicator(
      color: const Color(0xFF8B5CF6),
      onRefresh: () => _fetchOrders(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final order = _orders[index];
          return _buildOrderCardWebStyle(order);
        },
      ),
    );
  }

  Widget _buildOrderCardWebStyle(ShopOrderModel order) {
    final dateStr = order.createdAt != null
        ? DateFormat('dd MMM, hh:mm a').format(order.createdAt!)
        : 'N/A';
    final ownerName = order.buyerName.isNotEmpty ? order.buyerName : 'Admin';
    final orderIdFormatted =
        '#ORD${order.id.length > 5 ? order.id.substring(order.id.length - 5) : order.id}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order ID, Date & Status Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderIdFormatted,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$dateStr · $ownerName',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Dynamic Status Pill
              _buildStatusPill(order.status),
            ],
          ),

          const SizedBox(height: 14),

          // Current Status Label
          const Text(
            'CURRENT STATUS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF9CA3AF),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Order ${_getDisplayStatusName(order.status)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),

          const SizedBox(height: 16),

          // Horizontal Status Timeline Stepper
          _buildOrderTimelineStepper(order.status),

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 12),

          // Bottom Price & View Details Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${order.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2563EB),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderDetailScreen(
                        order: order,
                        isSeller: _modeIndex == 0,
                      ),
                    ),
                  );
                },
                child: const Row(
                  children: [
                    Text(
                      'View details',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Color(0xFF2563EB),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    String emoji = '⏳ ';
    Color bgColor = const Color(0xFFFEF3C7);
    Color textColor = const Color(0xFFD97706);

    switch (status.toLowerCase()) {
      case 'pending':
      case 'placed':
        emoji = '⏳ ';
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        break;
      case 'confirmed':
        emoji = '☑️ ';
        bgColor = const Color(0xFFEFF6FF);
        textColor = const Color(0xFF2563EB);
        break;
      case 'processing':
        emoji = '⚙️ ';
        bgColor = const Color(0xFFF3E8FF);
        textColor = const Color(0xFF7C3AED);
        break;
      case 'shipped':
        emoji = '🚚 ';
        bgColor = const Color(0xFFE0F2FE);
        textColor = const Color(0xFF0284C7);
        break;
      case 'delivered':
        emoji = '✅ ';
        bgColor = const Color(0xFFDCFCE7);
        textColor = const Color(0xFF15803D);
        break;
      case 'cancelled':
        emoji = '✕ ';
        bgColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFDC2626);
        break;
      default:
        emoji = '⏳ ';
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 11)),
          const SizedBox(width: 2),
          Text(
            _getDisplayStatusName(status),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTimelineStepper(String currentStatus) {
    final steps = [
      {'name': 'Placed', 'icon': Icons.assignment_outlined},
      {'name': 'Confirmed', 'icon': Icons.check},
      {'name': 'Processing', 'icon': Icons.settings_outlined},
      {'name': 'Shipped', 'icon': Icons.local_shipping_outlined},
      {'name': 'Delivered', 'icon': Icons.task_alt_outlined},
    ];

    final currentStepIndex = _getStepIndex(currentStatus);

    return Column(
      children: [
        // Line Bar Indicator
        Stack(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              color: const Color(0xFFF3F4F6),
            ),
            FractionallySizedBox(
              widthFactor: (currentStepIndex + 1) / steps.length,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Step Circles Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(steps.length, (index) {
            final isCompleted = index <= currentStepIndex;
            final step = steps[index];

            return Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCompleted ? Colors.white : const Color(0xFFF9FAFB),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCompleted
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE5E7EB),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    step['icon'] as IconData,
                    size: 15,
                    color: isCompleted
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF9CA3AF),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step['name'] as String,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: isCompleted
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isCompleted
                        ? const Color(0xFF1F2937)
                        : const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  int _getStepIndex(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'placed':
        return 0;
      case 'confirmed':
        return 1;
      case 'processing':
        return 2;
      case 'shipped':
        return 3;
      case 'delivered':
        return 4;
      default:
        return 0;
    }
  }

  String _getDisplayStatusName(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Placed';
      default:
        return status.isNotEmpty
            ? '${status[0].toUpperCase()}${status.substring(1)}'
            : 'Placed';
    }
  }
}
