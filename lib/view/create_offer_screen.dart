import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controller/auth_controller.dart';
import '../controller/service_controller.dart';
import '../model/client_model.dart';
import '../model/service_model.dart';
import '../model/offer_model.dart';
import '../services/offer_ai_service.dart';
import '../services/api_services.dart';

class CreateOfferScreen extends StatefulWidget {
  final ClientModel client;
  const CreateOfferScreen({super.key, required this.client});

  @override
  State<CreateOfferScreen> createState() => _CreateOfferScreenState();
}

class _CreateOfferScreenState extends State<CreateOfferScreen> {
  List<RecommendedOffer> _recommended = [];
  bool _loadingOffers = true;
  List<ServiceProductItem> _servicesList = [];

  bool _aiSuggested = true; // true = AI Suggested tab, false = Manual Offer
  String? _selectedServiceName;
  int _discountPercent = 20;
  int _validDays = 7;
  late DateTime _startDate;
  late DateTime _endDate;

  final TextEditingController _manualOfferCtrl = TextEditingController();
  final TextEditingController _discountCtrl = TextEditingController(text: '20');
  String? _generatedMessage;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now();
    _endDate = _startDate.add(Duration(days: _validDays));
    _loadInitialData();
  }

  @override
  void dispose() {
    _manualOfferCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final controllerServices =
          context.read<ServicesProductsController>().allItems;
      if (controllerServices.isNotEmpty) {
        _servicesList = controllerServices;
        debugPrint('LOADED ${_servicesList.length} SERVICES FROM CONTROLLER');
      } else {
        _servicesList = await ApiService.getServices();
        debugPrint('LOADED ${_servicesList.length} SERVICES FROM API');
      }
    } catch (e) {
      debugPrint('GET SERVICES ERROR (offer screen) => $e');
      try {
        _servicesList = await ApiService.getServices();
      } catch (err) {
        debugPrint('GET SERVICES RETRY ERROR => $err');
        _servicesList = [];
      }
    }

    if (_servicesList.isNotEmpty) {
      _selectedServiceName = _servicesList.first.name;
    }

    final offers = await OfferAiService.fetchRecommendedOffers(
      client: widget.client,
      services: _servicesList,
    );

    if (mounted) {
      setState(() {
        _recommended = offers;
        _loadingOffers = false;
      });
    }
  }

  void _updateValidDays(int days) {
    setState(() {
      _validDays = days;
      _endDate = _startDate.add(Duration(days: days));
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          _endDate = _startDate.add(Duration(days: _validDays));
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _generateMessage() async {
    setState(() {
      _generating = true;
      _generatedMessage = null;
    });

    final user = context.read<AuthController>().user;
    final salonName = user?.salonName ?? 'our salon';

    try {
      final manualOfferText =
          _aiSuggested ? null : _manualOfferCtrl.text.trim();

      String message = await OfferAiService.generatePersonalizedMessage(
        client: widget.client,
        services: _servicesList,
        selectedService: _selectedServiceName,
        discount: _discountPercent,
        validDays: _validDays,
        startDate: _startDate,
        endDate: _endDate,
        manualOffer: manualOfferText,
      );

      if (message.isEmpty) {
        message = _buildLocalFallbackMessage(manualOfferText, salonName);
      }

      if (mounted) {
        setState(() => _generatedMessage = message);
      }
    } catch (e) {
      debugPrint('GENERATE MESSAGE API ERROR => $e');
      if (mounted) {
        final fallback = _buildLocalFallbackMessage(
            _manualOfferCtrl.text.trim(), salonName);
        setState(() => _generatedMessage = fallback);
      }
    } finally {
      if (mounted) {
        setState(() => _generating = false);
      }
    }
  }

  String _buildLocalFallbackMessage(String? manualOffer, String salonName) {
    final name = widget.client.name;
    final serviceStr = _selectedServiceName ?? 'any of our salon services';
    final startStr = DateFormat('dd MMM yyyy').format(_startDate);
    final endStr = DateFormat('dd MMM yyyy').format(_endDate);

    String customText = '';
    if (manualOffer != null && manualOffer.isNotEmpty) {
      customText = '\n🎁 Special Deal: $manualOffer\n';
    }

    return '''✨ Exclusive Offer for You, $name! ✨

Hello $name! 👋 We loved having you at $salonName for your visit! As the festive season approaches, we'd love to make your celebrations even more special. ✨
$customText
🎁 Special Personalized Offer:
To welcome you back and help you shine bright, we're delighted to offer a special treat on $serviceStr!

💰 $_discountPercent% OFF (Exclusive for you!)
📅 Valid: $startStr to $endStr

Don't miss this chance to pamper yourself! 🛍️ Let us help you create your perfect look. 🥰

Ready to glow? Call or reply to this message to book your appointment today! 📞

— $salonName''';
  }

  void _copyMessage() {
    if (_generatedMessage == null) return;
    Clipboard.setData(ClipboardData(text: _generatedMessage!));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Message copied to clipboard! 📋')),
    );
  }

  Future<void> _sendOnWhatsApp() async {
    if (_generatedMessage == null) return;
    String phone = widget.client.phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (!phone.startsWith('91') && phone.length == 10) {
      phone = '91$phone';
    }
    final text = Uri.encodeComponent(_generatedMessage!);
    final url = Uri.parse('https://wa.me/$phone?text=$text');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch WhatsApp')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Personalized Offer'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Client Header Banner ────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9333EA), Color(0xFF6D28D9)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9333EA).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(
                    widget.client.name.isNotEmpty
                        ? widget.client.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.client.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.client.totalVisits} visits • ₹${(widget.client.totalSpent / 1000).toStringAsFixed(0)}K spent',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── AI Recommended Offers ──────────────────────────────
          Row(
            children: const [
              Icon(Icons.bolt_rounded, color: Color(0xFF9333EA), size: 20),
              SizedBox(width: 6),
              Text(
                'AI Recommended Offers',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loadingOffers)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_recommended.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFF9333EA), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Select services or customize parameters below to generate AI recommendations.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF9333EA)),
                    ),
                  ),
                ],
              ),
            )
          else
            ..._recommended.map(
              (o) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      final numMatch =
                          RegExp(r'\d+').firstMatch(o.discountLabel);
                      if (numMatch != null) {
                        final val = int.tryParse(numMatch.group(0)!);
                        if (val != null && val > 0) {
                          _discountPercent = val;
                          _discountCtrl.text = val.toString();
                        }
                      }
                      if (_servicesList.isNotEmpty) {
                        final matchedService = _servicesList.firstWhere(
                          (s) =>
                              o.title
                                  .toLowerCase()
                                  .contains(s.name.toLowerCase()) ||
                              o.description
                                  .toLowerCase()
                                  .contains(s.name.toLowerCase()),
                          orElse: () => _servicesList.first,
                        );
                        _selectedServiceName = matchedService.name;
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Applied AI Offer: ${o.title}'),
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
                                o.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              if (o.description.isNotEmpty)
                                Text(
                                  o.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            o.discountLabel,
                            style: const TextStyle(
                              color: Color(0xFF9333EA),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 20),

          // ── Customize Offer Section ────────────────────────────
          const Text(
            'Customize Offer',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _offerToggleButton(
                    label: 'AI Suggested',
                    icon: Icons.auto_awesome,
                    selected: _aiSuggested,
                    onTap: () => setState(() => _aiSuggested = true),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _offerToggleButton(
                    label: 'Manual Offer',
                    icon: Icons.edit_note_rounded,
                    selected: !_aiSuggested,
                    onTap: () => setState(() => _aiSuggested = false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (!_aiSuggested) ...[
            const Text(
              'Your Offer Description',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _manualOfferCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'e.g. Free head massage with any facial above ₹1000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 16),
          ],

          const Text(
            'Service',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Builder(
            builder: (context) {
              final Map<String, ServiceProductItem> uniqueMap = {};
              for (final s in _servicesList) {
                final name = s.name.trim();
                if (name.isNotEmpty && !uniqueMap.containsKey(name)) {
                  uniqueMap[name] = s;
                }
              }
              final uniqueList = uniqueMap.values.toList();
              final String? activeName = (_selectedServiceName != null && uniqueMap.containsKey(_selectedServiceName!.trim()))
                  ? _selectedServiceName!.trim()
                  : null;

              return DropdownButtonFormField<String>(
                value: activeName,
                hint: const Text('Select service'),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                items: uniqueList.map((s) {
                  final name = s.name.trim();
                  final priceStr =
                      s.price > 0 ? ' (₹${s.price.toStringAsFixed(0)})' : '';
                  return DropdownMenuItem<String>(
                    value: name,
                    child: Text('$name$priceStr'),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedServiceName = v),
              );
            },
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Discount %',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _discountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      onChanged: (v) {
                        setState(() {
                          _discountPercent = int.tryParse(v) ?? 0;
                        });
                      },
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
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<int>(
                      value: _validDays,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: [7, 14, 30]
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text('$d days'),
                              ))
                          .toList(),
                      onChanged: (v) => _updateValidDays(v ?? 7),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(isStart: true),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Start Date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      DateFormat('dd-MM-yyyy').format(_startDate),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(isStart: false),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'End Date',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      DateFormat('dd-MM-yyyy').format(_endDate),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Offer valid: ${DateFormat('dd MMM yyyy').format(_startDate)} → ${DateFormat('dd MMM yyyy').format(_endDate)} ($_validDays days)',
              style: const TextStyle(
                color: Colors.purple,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: _generating ? null : _generateMessage,
            icon: _generating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.auto_awesome),
            label: const Text('Generate AI Message'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9333EA),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          if (_generatedMessage != null) ...[
            const SizedBox(height: 16),
            const Text(
              'Message Preview',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _generatedMessage!,
                style: const TextStyle(color: Colors.white, height: 1.4),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _copyMessage,
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _sendOnWhatsApp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.chat, color: Colors.white, size: 16),
                    label: const Text('WhatsApp'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _offerToggleButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [Color(0xFF9333EA), Color(0xFF6D28D9)],
                )
              : null,
          color: selected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF9333EA).withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
