import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/business_controller.dart';
import 'package:salon_app/controller/review_controller.dart';
import 'package:salon_app/view/review_list_screen.dart';
import 'package:share_plus/share_plus.dart';

class ReviewQRScreen extends StatefulWidget {
  final String businessId;
  final String businessName;

  const ReviewQRScreen({
    super.key,
    required this.businessId,
    required this.businessName,
  });

  @override
  State<ReviewQRScreen> createState() => _ReviewQRScreenState();
}

class _ReviewQRScreenState extends State<ReviewQRScreen> {
  String? _effectiveBusinessId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveBusinessId();
    });
  }

  Future<void> _resolveBusinessId() async {
    try {
      final businessCtrl = context.read<BusinessController>();
      if (businessCtrl.businessModel == null) {
        await businessCtrl.getBusinessProfile();
      }
      final b = businessCtrl.businessModel;
      final user = context.read<AuthController>().user;
      final resolvedId = (user?.effectiveBusinessId != null && user!.effectiveBusinessId.isNotEmpty)
          ? user.effectiveBusinessId
          : ((b?.id != null && b!.id!.isNotEmpty)
              ? b.id
              : null);

      if (mounted && resolvedId != null && resolvedId.isNotEmpty) {
        setState(() {
          _effectiveBusinessId = resolvedId;
        });
      }

      debugPrint('USER ID => ${user?.id}');
      debugPrint('BUSINESS ID => ${_effectiveBusinessId ?? widget.businessId}');
      debugPrint('SHARE URL => $_reviewUrl');
    } catch (_) {}
  }

  String get _businessName {
    final b = context.read<BusinessController>().businessModel;
    if (b?.businessName != null && b!.businessName!.isNotEmpty) {
      return b.businessName!;
    }
    return widget.businessName;
  }

  String get _reviewUrl {
    final id = (_effectiveBusinessId != null && _effectiveBusinessId!.isNotEmpty)
        ? _effectiveBusinessId!
        : widget.businessId;
    return 'https://beautyleapai.netlify.app/review/$id';
  }

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: _reviewUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Text('Review URL copied to clipboard'),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareUrl(BuildContext context) {
    final String message =
        '''
🌟 Leave a Review for $_businessName 🌟

We value your feedback! Please take a moment to share your experience.

🔗 Review Link: $_reviewUrl

Thank you for your support! 🙏
    ''';
    Share.share(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildQRCode(),
                      const SizedBox(height: 24),
                      _buildUrlSection(context),
                      const SizedBox(height: 20),
                      _buildHowToUseSection(),
                      const SizedBox(height: 24),
                      _buildShareButtons(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Review QR Code',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Share with customers for reviews',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
            ],
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, color: Colors.grey.shade400),
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCode() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade100, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          QrImageView(
            data: _reviewUrl,
            version: QrVersions.auto,
            size: 220,
            backgroundColor: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            'Customers can scan this QR code to leave reviews',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildUrlSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review URL',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    _reviewUrl,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _copyToClipboard(context),
                icon: const Icon(
                  Icons.copy_all_outlined,
                  size: 20,
                  color: Colors.white,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF9333EA),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHowToUseSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF5FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How to use:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B21A8),
            ),
          ),
          const SizedBox(height: 8),
          _buildBulletItem('Display QR code at your business location'),
          _buildBulletItem('Share the URL via WhatsApp or SMS'),
          _buildBulletItem('Print the QR code on receipts or cards'),
          _buildBulletItem('Customers can scan and leave reviews instantly'),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(
              color: Color(0xFF6B21A8),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF6B21A8), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareButtons(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _copyToClipboard(context),
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copy URL'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  foregroundColor: Colors.grey.shade700,
                  side: BorderSide(color: Colors.grey.shade200),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _shareUrl(context),
                icon: const Icon(Icons.share, size: 18),
                label: const Text('Share'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => ReviewController(),
                    child: const ReviewListScreen(),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.star, color: Colors.amber, size: 18),
            label: const Text('View All Ratings & Reviews'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
