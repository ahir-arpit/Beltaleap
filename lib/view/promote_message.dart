import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/service_controller.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/model/offer_model.dart';
import 'package:salon_app/model/service_model.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/services/offer_ai_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PromoteMessageScreen extends StatefulWidget {
  final List<ClientModel> selectedClients;

  const PromoteMessageScreen({super.key, required this.selectedClients});

  @override
  State<PromoteMessageScreen> createState() => _PromoteMessageScreenState();
}

class _PromoteMessageScreenState extends State<PromoteMessageScreen> {
  // ── Colors ─────────────────────────────────────────────
  static const _purple = Color(0xFF752FED);
  static const _deepPurple = Color(0xFF9125BF);
  static const _bgLight = Color(0xFFF8FAFC);
  static const _darkBoxBg = Color(0xFF0F172A);

  // ── State ─────────────────────────────────────────────────
  int _selectedTab = 0; // 0 = AI Suggested, 1 = Manual Offer
  String _selectedService = 'All Services';
  final TextEditingController _discountCtrl = TextEditingController(text: '20');
  String _validForDays = '7 days';
  DateTime _startDate = DateTime.now();
  late DateTime _endDate;
  final TextEditingController _manualOfferCtrl = TextEditingController();
  final TextEditingController _msgController = TextEditingController();
  bool _isGeneratingAI = false;
  bool _isSending = false;
  bool _isEditingPreview = false;

  List<ServiceProductItem> _realServices = [];

  final List<String> _validityOptions = ['7 days', '14 days', '30 days'];

  @override
  void initState() {
    super.initState();
    _endDate = _startDate.add(const Duration(days: 7));
    _loadServices();
  }

  List<RecommendedOffer> _aiOffers = [];
  bool _loadingAiOffers = false;

  Future<void> _loadServices() async {
    List<ServiceProductItem> servicesToUse = [];
    try {
      final controllerServices = context.read<ServicesProductsController>().allItems;
      if (controllerServices.isNotEmpty) {
        servicesToUse = controllerServices;
      } else {
        servicesToUse = await ApiService.getServices();
      }
    } catch (_) {
      try {
        servicesToUse = await ApiService.getServices();
      } catch (_) {}
    }

    if (mounted) {
      setState(() => _realServices = servicesToUse);
    }

    if (widget.selectedClients.isNotEmpty) {
      setState(() => _loadingAiOffers = true);
      try {
        final offers = await OfferAiService.fetchRecommendedOffers(
          client: widget.selectedClients.first,
          services: servicesToUse,
        );
        if (mounted) setState(() => _aiOffers = offers);
      } catch (e) {
        debugPrint('FETCH AI OFFERS ERROR => $e');
      } finally {
        if (mounted) setState(() => _loadingAiOffers = false);
      }
    }
  }

  @override
  void dispose() {
    _discountCtrl.dispose();
    _manualOfferCtrl.dispose();
    _msgController.dispose();
    super.dispose();
  }

  int get _validityDaysCount {
    switch (_validForDays) {
      case '14 days':
        return 14;
      case '30 days':
        return 30;
      case '7 days':
      default:
        return 7;
    }
  }

  void _updateValidityDays(String? newValue) {
    if (newValue == null) return;
    setState(() {
      _validForDays = newValue;
      _endDate = _startDate.add(Duration(days: _validityDaysCount));
    });
  }

  void _updateStartDate(DateTime newDate) {
    setState(() {
      _startDate = newDate;
      _endDate = _startDate.add(Duration(days: _validityDaysCount));
    });
  }

  void _generateDefaultAIMessage() {
    final clientName = widget.selectedClients.isNotEmpty
        ? widget.selectedClients.first.name
        : 'Valued Customer';
    final user = context.read<AuthController>().user;
    final salonName = user?.salonName ?? 'our salon';
    final discount = _discountCtrl.text.trim().isEmpty ? '20' : _discountCtrl.text.trim();
    final startStr = DateFormat('dd MMM yyyy').format(_startDate);
    final endStr = DateFormat('dd MMM yyyy').format(_endDate);
    final serviceStr = _selectedService == 'All Services' ? 'any of our salon services' : _selectedService;

    String customDetail = '';
    if (_selectedTab == 1 && _manualOfferCtrl.text.trim().isNotEmpty) {
      customDetail = '\n🎁 Special Deal: ${_manualOfferCtrl.text.trim()}\n';
    }

    _msgController.text = '''✨ Exclusive Offer for You, $clientName! ✨

Hello $clientName! 👋 We loved having you at $salonName for your visit! As the festive season approaches, we'd love to make your celebrations even more special and sparkling. ✨
$customDetail
🎁 Special Personalized Offer:
To welcome you back and help you shine bright, we're delighted to offer a special treat on $serviceStr!

💰 $discount% OFF (Exclusive for you!)
📅 Valid: $startStr to $endStr

Don't miss this chance to pamper yourself and look radiant! 🛍️ Let us help you create your perfect look. 🥰

Ready to glow? Call or reply to this message to book your appointment today! 📞

— $salonName''';
  }

  Future<void> _handleGenerateAIMessage() async {
    setState(() => _isGeneratingAI = true);
    try {
      final client = widget.selectedClients.isNotEmpty ? widget.selectedClients.first : null;
      if (client == null) {
        _generateDefaultAIMessage();
        return;
      }
      final manualOfferText = _selectedTab == 1 ? _manualOfferCtrl.text.trim() : null;
      final discountVal = int.tryParse(_discountCtrl.text.trim()) ?? 20;

      final message = await OfferAiService.generatePersonalizedMessage(
        client: client,
        services: _realServices,
        selectedService: _selectedService == 'All Services' ? null : _selectedService,
        discount: discountVal,
        validDays: _validityDaysCount,
        startDate: _startDate,
        endDate: _endDate,
        manualOffer: manualOfferText,
      );

      if (message.isNotEmpty) {
        _msgController.text = message;
      } else {
        _generateDefaultAIMessage();
      }
      _showSnack('AI Message Generated Successfully! ✨');
    } catch (e) {
      debugPrint('GENERATE AI MESSAGE ERROR => $e');
      _generateDefaultAIMessage();
      _showSnack('Generated offer message! ✨');
    } finally {
      if (mounted) setState(() => _isGeneratingAI = false);
    }
  }

  // ── Send via WhatsApp ─────────────────────────────────────
  Future<void> _sendMessages() async {
    final msg = _msgController.text.trim();
    if (msg.isEmpty) {
      _showSnack('Please generate or enter a message first', isError: true);
      return;
    }

    setState(() => _isSending = true);

    int sent = 0;
    for (final client in widget.selectedClients) {
      final personalised = msg.replaceAll('{name}', client.name);
      String phone = client.phone.replaceAll(RegExp(r'[^\d+]'), '');
      if (!phone.startsWith('+')) phone = '+91$phone';

      final uri = Uri.parse(
        'https://wa.me/${phone.replaceAll('+', '')}?text=${Uri.encodeComponent(personalised)}',
      );

      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          sent++;
          if (widget.selectedClients.length > 1) {
            await Future.delayed(const Duration(milliseconds: 800));
          }
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() => _isSending = false);

    if (sent > 0) {
      _showSnack('Message sent to $sent customer${sent > 1 ? 's' : ''}! ✅');
    } else {
      _showSnack('Could not open WhatsApp', isError: true);
    }
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _msgController.text));
    _showSnack('Message copied to clipboard! 📋');
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red[600] : Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Preview & Send Modal (Matching Image 4) ───────────────
  void _openPreviewSendModal() {
    final firstClient = widget.selectedClients.isNotEmpty
        ? widget.selectedClients.first.name
        : 'Customer';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).padding.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modal Top Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFDCFCE7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chat_bubble_rounded,
                    color: Color(0xFF16A34A),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Preview & Send',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.grey),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            // Recipients Chip
            const Text(
              'Recipients',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.selectedClients.length} customer${widget.selectedClients.length > 1 ? 's' : ''} selected',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                firstClient,
                style: const TextStyle(
                  color: _purple,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Message Preview Box (WhatsApp Style)
            const Text(
              'Message Preview',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7).withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.chat_bubble_rounded,
                    color: Color(0xFF16A34A),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _msgController.text,
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF166534),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _sendMessages,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.send_rounded, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Send via WhatsApp',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstClient = widget.selectedClients.isNotEmpty
        ? widget.selectedClients.first
        : null;

    return Scaffold(
      backgroundColor: _bgLight,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.of(context).padding.top + 8,
            16,
            8,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: Color(0xFFE82EA5),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Create Personalized Offer',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    firstClient?.name ?? 'Customer',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Customer Banner Card (Image 1 top purple card) ───────
            if (firstClient != null) _buildCustomerBanner(firstClient),
            const SizedBox(height: 16),

            // ── AI Recommended Offers Section (Image 1) ──────────────
            _buildAIRecommendedOffers(),
            const SizedBox(height: 16),

            // ── Customize Offer Card (Images 1 & 2) ──────────────────
            _buildCustomizeOfferCard(),
            const SizedBox(height: 16),

            // ── Message Preview Box (Image 3) ────────────────────────
            if (_msgController.text.trim().isNotEmpty) ...[
              _buildMessagePreviewBox(),
              const SizedBox(height: 80),
            ],
          ],
        ),
      ),

      // ── Bottom Action Buttons (Copy, WhatsApp, Preview) ────────────
      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  // ── Customer Banner Card ───────────────────────────────────────
  Widget _buildCustomerBanner(ClientModel client) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_purple, _deepPurple],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _purple.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withOpacity(0.25),
            child: Text(
              client.initial,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                client.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${client.totalVisits} visits • ₹${client.totalSpent >= 1000 ? '${(client.totalSpent / 1000).toStringAsFixed(0)}K' : client.totalSpent.toStringAsFixed(0)} spent',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── AI Recommended Offers ─────────────────────────────────────
  Widget _buildAIRecommendedOffers() {
    if (_loadingAiOffers) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(
          child: CircularProgressIndicator(strokeWidth: 2, color: _purple),
        ),
      );
    }

    final client = widget.selectedClients.isNotEmpty ? widget.selectedClients.first : null;
    final offers = _aiOffers.isNotEmpty
        ? _aiOffers
        : (client != null
            ? OfferAiService.generateFallbackOffers(client, _realServices)
            : <RecommendedOffer>[]);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              Icon(Icons.bolt_rounded, color: Color(0xFFA855F7), size: 20),
              SizedBox(width: 8),
              Text(
                'AI Recommended Offers',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: offers.map((offer) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      final numMatch = RegExp(r'\d+').firstMatch(offer.discountLabel);
                      if (numMatch != null) {
                        _discountCtrl.text = numMatch.group(0)!;
                      }
                      if (_realServices.isNotEmpty) {
                        final matched = _realServices.firstWhere(
                          (s) =>
                              offer.title.toLowerCase().contains(s.name.toLowerCase()) ||
                              offer.description.toLowerCase().contains(s.name.toLowerCase()),
                          orElse: () => _realServices.first,
                        );
                        _selectedService = matched.name.trim();
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Applied AI Offer: ${offer.title}'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBF7FF),
                      border: Border.all(color: const Color(0xFFE9D5FF)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                offer.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              if (offer.description.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  offer.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (offer.discountLabel.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3E8FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              offer.discountLabel,
                              style: const TextStyle(
                                color: Color(0xFF9333EA),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── Customize Offer Card ──────────────────────────────────────
  Widget _buildCustomizeOfferCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          const Text(
            'Customize Offer',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          // Segmented Tab Toggle (AI Suggested vs Manual Offer)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedTab == 0 ? _purple : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: _selectedTab == 0 ? Colors.white : Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'AI Suggested',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 0 ? Colors.white : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedTab == 1 ? _purple : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_note_rounded,
                            size: 18,
                            color: _selectedTab == 1 ? Colors.white : Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Manual Offer',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 1 ? Colors.white : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Manual Offer Description Field
          if (_selectedTab == 1) ...[
            const Text(
              'Your Offer Description',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _manualOfferCtrl,
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'e.g. Free head massage with any facial above ₹1000',
                hintStyle: TextStyle(fontSize: 12, color: Colors.grey[400]),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Service Dropdown
          const Text(
            'Service',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          Builder(
            builder: (context) {
              final Map<String, ServiceProductItem> uniqueServicesMap = {};
              for (final s in _realServices) {
                final name = s.name.trim();
                if (name.isNotEmpty && !uniqueServicesMap.containsKey(name)) {
                  uniqueServicesMap[name] = s;
                }
              }
              final uniqueServicesList = uniqueServicesMap.values.toList();
              final String activeSelectedService =
                  (uniqueServicesMap.containsKey(_selectedService.trim()) || _selectedService == 'All Services')
                      ? _selectedService.trim()
                      : 'All Services';

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: activeSelectedService,
                    isExpanded: true,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                    items: [
                      const DropdownMenuItem<String>(
                        value: 'All Services',
                        child: Text('All Services'),
                      ),
                      ...uniqueServicesList.map((s) {
                        final name = s.name.trim();
                        final priceStr =
                            s.price > 0 ? ' (₹${s.price.toStringAsFixed(0)})' : '';
                        return DropdownMenuItem<String>(
                          value: name,
                          child: Text('$name$priceStr'),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedService = val);
                    },
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Discount % and Valid For Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Discount %',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _discountCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Valid for',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _validForDays,
                          isExpanded: true,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                          items: _validityOptions
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(v),
                                ),
                              )
                              .toList(),
                          onChanged: _updateValidityDays,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Start Date and End Date Pickers Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Start Date',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) _updateStartDate(picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('dd-MM-yyyy').format(_startDate),
                              style: const TextStyle(fontSize: 13),
                            ),
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'End Date',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('dd-MM-yyyy').format(_endDate),
                            style: const TextStyle(fontSize: 13),
                          ),
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Offer Validity Banner (Soft purple)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_available_rounded, color: _purple, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Offer valid: ${DateFormat('dd MMM yyyy').format(_startDate)} → ${DateFormat('dd MMM yyyy').format(_endDate)} ($_validityDaysCount days)',
                    style: const TextStyle(
                      color: _purple,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Generate AI Message Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isGeneratingAI ? null : _handleGenerateAIMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF3E8FF),
                foregroundColor: _purple,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isGeneratingAI
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _purple,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.autorenew_rounded, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Generate AI Message',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Message Preview Box (Image 3) ──────────────────────────────
  Widget _buildMessagePreviewBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Message Preview',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _isEditingPreview = !_isEditingPreview),
              icon: Icon(
                _isEditingPreview ? Icons.check_rounded : Icons.edit_rounded,
                size: 16,
                color: _purple,
              ),
              label: Text(
                _isEditingPreview ? 'Done' : 'Edit',
                style: const TextStyle(
                  color: _purple,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _darkBoxBg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: _isEditingPreview
              ? TextField(
                  controller: _msgController,
                  maxLines: 10,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                  ),
                )
              : Text(
                  _msgController.text,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
        ),
      ],
    );
  }

  // ── Bottom Action Bar (Copy, WhatsApp, Preview) ───────────────
  Widget _buildBottomActionBar() {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        bottomPadding > 0 ? bottomPadding + 8 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Copy Button
          Expanded(
            child: SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _copyToClipboard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF1F5F9),
                  foregroundColor: const Color(0xFF334155),
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.copy_rounded, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Copy',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // WhatsApp Button
          Expanded(
            child: SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _isSending ? null : _sendMessages,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_rounded, size: 14),
                    SizedBox(width: 4),
                    FittedBox(
                      child: Text(
                        'WhatsApp',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Preview Button
          Expanded(
            child: SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _openPreviewSendModal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC084FC),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Preview',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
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
}
