import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:salon_app/model/order_model.dart';
import 'package:salon_app/services/order_service.dart';

class OrderDetailScreen extends StatefulWidget {
  final ShopOrderModel order;
  final bool isSeller;

  const OrderDetailScreen({
    super.key,
    required this.order,
    this.isSeller = false,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late String _currentStatus;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() {
      _isUpdating = true;
    });

    try {
      final success = await OrderService().updateOrderStatus(widget.order.id, newStatus);
      if (success) {
        setState(() {
          _currentStatus = newStatus;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order status updated to ${newStatus.toUpperCase()}!'),
              backgroundColor: const Color(0xFF16A34A),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderIdFormatted = '#ORD${widget.order.id.length > 5 ? widget.order.id.substring(widget.order.id.length - 5) : widget.order.id}';
    final dateStr = widget.order.createdAt != null
        ? DateFormat('d MMM yyyy, hh:mm a').format(widget.order.createdAt!)
        : 'N/A';

    return Scaffold(
      backgroundColor: const Color(0xFFAA55DD),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar Header & Progress Stepper Line
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  _buildTopHeader(context, orderIdFormatted, dateStr),
                  const SizedBox(height: 14),
                  _buildHeaderProgressStepper(_currentStatus),
                ],
              ),
            ),

            // Content Area Container
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 20),
                  children: [
                    // Section 1: Buyer Info (for Seller view) or Seller Info (for Buyer view)
                    widget.isSeller ? _buildBuyerCard() : _buildSellerCard(),

                    const SizedBox(height: 14),

                    // Section 2: Delivery Address
                    _buildAddressCard(),

                    const SizedBox(height: 14),

                    // Section 3: Order Items & Total
                    _buildItemsCard(),

                    // Section 4: Update Status Action Buttons (for Seller view)
                    if (widget.isSeller && _currentStatus.toLowerCase() != 'delivered' && _currentStatus.toLowerCase() != 'cancelled') ...[
                      const SizedBox(height: 14),
                      _buildUpdateStatusCard(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, String orderId, String dateStr) {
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order $orderId',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              dateStr,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
        const Spacer(),

        // Dynamic Status Badge
        _buildStatusBadge(_currentStatus),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 11)),
          Text(
            status.toUpperCase(),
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

  Widget _buildHeaderProgressStepper(String currentStatus) {
    final steps = ['Pending', 'Confirmed', 'Processing', 'Shipped', 'Delivered'];
    final currentStep = _getStepIndex(currentStatus);

    return Column(
      children: [
        // Horizontal Line indicator
        Stack(
          children: [
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            FractionallySizedBox(
              widthFactor: (currentStep + 1) / steps.length,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Step Label Names Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(steps.length, (index) {
            final isCompleted = index <= currentStep;
            return Text(
              steps[index],
              style: TextStyle(
                fontSize: 10,
                fontWeight: isCompleted ? FontWeight.bold : FontWeight.w500,
                color: isCompleted ? Colors.white : Colors.white.withOpacity(0.6),
              ),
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

  // Buyer Info Card (For Seller View)
  Widget _buildBuyerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFF3E8FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline,
              color: Color(0xFF8B5CF6),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BUYER',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9CA3AF),
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  widget.order.buyerName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                if (widget.order.buyerPhone.isNotEmpty)
                  Text(
                    widget.order.buyerPhone,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                if (widget.order.buyer?.email?.isNotEmpty == true)
                  Text(
                    widget.order.buyer!.email!,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Seller Info Card (For Buyer View)
  Widget _buildSellerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFF3E8FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: Color(0xFF8B5CF6),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SELLER',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9CA3AF),
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  widget.order.sellerName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                if (widget.order.sellerPhone.isNotEmpty)
                  Text(
                    widget.order.sellerPhone,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                if (widget.order.sellerEmail.isNotEmpty)
                  Text(
                    widget.order.sellerEmail,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Delivery Address Card with Landmark support
  Widget _buildAddressCard() {
    final addr = widget.order.address;
    final name = addr?.fullName?.isNotEmpty == true ? addr!.fullName! : widget.order.buyerName;
    final phone = addr?.phone?.isNotEmpty == true ? addr!.phone! : widget.order.buyerPhone;
    final street = addr?.street?.isNotEmpty == true ? addr!.street! : '';
    final landmark = addr?.landmark?.isNotEmpty == true ? addr!.landmark! : '';
    final city = addr?.city?.isNotEmpty == true ? addr!.city! : '';
    final state = addr?.state?.isNotEmpty == true ? addr!.state! : '';
    final zip = addr?.zipCode?.isNotEmpty == true ? addr!.zipCode! : '';

    final String cityStateZip = [
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
      if (zip.isNotEmpty) zip,
    ].join(state.isNotEmpty ? ', ' : ' — ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFBAE6FD)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.location_on_outlined, color: Color(0xFF0284C7), size: 18),
              SizedBox(width: 6),
              Text(
                'Delivery Address',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 3),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF0284C7)),
                const SizedBox(width: 4),
                Text(
                  phone,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                ),
              ],
            ),
          ],
          if (street.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              street,
              style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
            ),
          ],
          if (landmark.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.push_pin_outlined, size: 12, color: Color(0xFFEC4899)),
                const SizedBox(width: 4),
                Text(
                  'Landmark: $landmark',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
          if (cityStateZip.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              cityStateZip,
              style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
            ),
          ],
        ],
      ),
    );
  }

  // Items & Total Amount Card
  Widget _buildItemsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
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
              const Icon(Icons.inventory_2_outlined, color: Color(0xFF8B5CF6), size: 18),
              const SizedBox(width: 6),
              Text(
                'Items (${widget.order.items.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Items List
          Column(
            children: widget.order.items.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF3F4F6)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.card_giftcard,
                        color: Color(0xFF8B5CF6),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.displayName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '₹${item.price.toStringAsFixed(0)} × ${item.quantity}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '₹${(item.price * item.quantity).toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const Divider(height: 20, color: Color(0xFFF3F4F6)),

          // Total Amount Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                '₹${widget.order.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B5CF6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Update Status Card for Sellers
  Widget _buildUpdateStatusCard() {
    final s = _currentStatus.toLowerCase();
    String primaryButtonLabel = 'Confirm Order';
    IconData primaryIcon = Icons.check;
    Color primaryColor = const Color(0xFF2563EB);
    String nextStatus = 'confirmed';

    if (s == 'pending' || s == 'placed') {
      primaryButtonLabel = '✓ Confirm Order';
      primaryIcon = Icons.check;
      primaryColor = const Color(0xFF2563EB);
      nextStatus = 'confirmed';
    } else if (s == 'confirmed') {
      primaryButtonLabel = '⚙ Mark as Processing';
      primaryIcon = Icons.sync;
      primaryColor = const Color(0xFF4F46E5);
      nextStatus = 'processing';
    } else if (s == 'processing') {
      primaryButtonLabel = '🚚 Mark as Shipped';
      primaryIcon = Icons.local_shipping;
      primaryColor = const Color(0xFF6366F1);
      nextStatus = 'shipped';
    } else if (s == 'shipped') {
      primaryButtonLabel = '📦 Mark as Delivered';
      primaryIcon = Icons.check_circle_outline;
      primaryColor = const Color(0xFF16A34A);
      nextStatus = 'delivered';
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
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
              Icon(Icons.bolt, color: Color(0xFFF59E0B), size: 18),
              SizedBox(width: 6),
              Text(
                'Update Status',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Primary Step Forward Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isUpdating ? null : () => _updateStatus(nextStatus),
              icon: Icon(primaryIcon, size: 18),
              label: Text(
                primaryButtonLabel,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Cancel Order Button (Light Red)
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFEF2F2),
                foregroundColor: const Color(0xFFEF4444),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                ),
              ),
              onPressed: _isUpdating ? null : () => _updateStatus('cancelled'),
              icon: const Icon(Icons.close, size: 18, color: Color(0xFFEF4444)),
              label: const Text(
                'Cancel Order',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFEF4444)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
