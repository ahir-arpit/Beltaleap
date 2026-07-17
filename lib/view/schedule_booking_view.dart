// view/schedule_booking_view.dart — Schedule Booking Screen
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// Controllers
import 'package:salon_app/controller/booking_controller.dart';
import 'package:salon_app/controller/client_controller.dart';
import 'package:salon_app/controller/add_servicecontroller.dart';

// Models
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/model/service_model.dart';

// Utils
import 'package:salon_app/utils/app_colours.dart';

class ScheduleBookingView extends StatefulWidget {
  const ScheduleBookingView({super.key});

  @override
  State<ScheduleBookingView> createState() => _ScheduleBookingViewState();
}

class _ScheduleBookingViewState extends State<ScheduleBookingView> {
  // Client selection mode: 'existing' or 'new'
  String _clientMode = 'existing';

  // Existing client selection state
  ClientModel? _selectedExistingClient;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showSuggestions = false;

  // New client form state
  final TextEditingController _newClientNameController = TextEditingController();
  final TextEditingController _newClientPhoneController = TextEditingController();

  // Date and Time selection state
  DateTime? _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;

  // Selected services state
  final List<ServiceProductItem> _selectedServices = [];

  // Notes state
  final TextEditingController _notesController = TextEditingController();

  // Submission loading indicator
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // ── HIGHLIGHT: ASYNCHRONOUS INITIALIZATION TO PREVENT UI DELAY ──
    // Load clients and services in the background immediately after the view loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientController>().loadClients();
      context.read<AddServicecontroller>().fetchItems();
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
        _showSuggestions = _searchQuery.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _newClientNameController.dispose();
    _newClientPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ── HELPER: DATE PICKER DIALOG ──
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.purple500,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // ── HELPER: TIME PICKER DIALOG ──
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.purple500,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // ── HELPER: SERVICES PICKER BOTTOM SHEET ──
  void _showServicesPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return StatefulBuilder(
              builder: (BuildContext context, StateSetter setModalState) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Add Services',
                          style: GoogleFonts.playfairDisplay(
                            color: AppColors.purple700,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // List of available services
                      Expanded(
                        child: Consumer<AddServicecontroller>(
                          builder: (context, serviceCtrl, _) {
                            if (serviceCtrl.isLoading) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.purple500,
                                ),
                              );
                            }

                            final allServices = serviceCtrl.items
                                .where((item) => item.type.toLowerCase() == 'service')
                                .toList();

                            if (allServices.isEmpty) {
                              return const Center(
                                child: Text('No services available'),
                              );
                            }

                            return ListView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: allServices.length,
                              itemBuilder: (context, idx) {
                                final service = allServices[idx];
                                final isAdded = _selectedServices.any(
                                    (s) => s.id == service.id);

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 1,
                                  color: isAdded
                                      ? AppColors.purple50.withOpacity(0.5)
                                      : Colors.white,
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 6,
                                    ),
                                    title: Text(
                                      service.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isAdded
                                            ? AppColors.purple700
                                            : Colors.black87,
                                      ),
                                    ),
                                    subtitle: Row(
                                      children: [
                                        if (service.durationMinutes != null || service.duration != null) ...[
                                          const Icon(
                                            Icons.access_time,
                                            size: 13,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${service.durationMinutes ?? service.duration ?? 0} mins',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          const SizedBox(width: 12),
                                        ],
                                        Text(
                                          '₹${service.price.toStringAsFixed(0)}',
                                          style: TextStyle(
                                            color: AppColors.purple500,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: isAdded
                                        ? const CircleAvatar(
                                            backgroundColor: AppColors.purple500,
                                            radius: 12,
                                            child: Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          )
                                        : const CircleAvatar(
                                            backgroundColor: AppColors.purple50,
                                            radius: 12,
                                            child: Icon(
                                              Icons.add,
                                              color: AppColors.purple500,
                                              size: 14,
                                            ),
                                          ),
                                    onTap: () {
                                      setModalState(() {
                                        setState(() {
                                          if (isAdded) {
                                            _selectedServices.removeWhere(
                                                (s) => s.id == service.id);
                                          } else {
                                            _selectedServices.add(service);
                                          }
                                        });
                                      });
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ── HELPER: BOOKING FORM VALIDATION ──
  bool _isValid() {
    if (_clientMode == 'existing' && _selectedExistingClient == null) {
      return false;
    }
    if (_clientMode == 'new' &&
        (_newClientNameController.text.trim().isEmpty ||
            _newClientPhoneController.text.trim().isEmpty)) {
      return false;
    }
    if (_selectedDate == null || _selectedTime == null) {
      return false;
    }
    if (_selectedServices.isEmpty) {
      return false;
    }
    return true;
  }

  // ── HIGHLIGHT: SUBMIT BOOKING CALL ──
  Future<void> _submitBooking() async {
    if (!_isValid() || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      // 1. Prepare client payload
      final Map<String, dynamic> clientData;
      if (_clientMode == 'existing') {
        clientData = {
          '_id': _selectedExistingClient!.id,
          'name': _selectedExistingClient!.name,
          'phone': _selectedExistingClient!.phone,
        };
      } else {
        clientData = {
          'name': _newClientNameController.text.trim(),
          'phone': _newClientPhoneController.text.trim(),
        };
      }

      // 2. Prepare services payload
      final List<Map<String, dynamic>> servicesData = _selectedServices.map((s) {
        return {
          'service': {
            '_id': s.id,
            'name': s.name,
            'price': s.price.toInt(),
            'duration': (s.durationMinutes ?? s.duration ?? 0).toInt(),
          },
          'name': s.name,
          'price': s.price.toInt(),
          'duration': (s.durationMinutes ?? s.duration ?? 0).toInt(),
        };
      }).toList();

      // Calculate totals
      final int totalPrice = _selectedServices.fold(0, (sum, item) => sum + item.price.toInt());
      final int totalDuration = _selectedServices.fold(0, (sum, item) => sum + (item.durationMinutes ?? item.duration ?? 0));

      // Construct booking date
      final DateTime bookingDate = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      // Build overall booking body Map
      final Map<String, dynamic> bookingBody = {
        'client': clientData,
        'services': servicesData,
        'date': bookingDate.toIso8601String(),
        'time': '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
        'status': 'scheduled',
        'totalPrice': totalPrice,
        'totalDuration': totalDuration,
        'notes': _notesController.text.trim(),
      };

      // 3. Fire API via BookingController
      final success = await context.read<BookingController>().createBooking(bookingBody);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking scheduled successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context); // Go back to Home / Dashboard
        } else {
          final error = context.read<BookingController>().error ?? 'Failed to schedule booking';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $error'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An unexpected error occurred: $e'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── TOP HEADER CARD & CLIENT PICKER SECTION ──
            _buildTopClientCard(),

            // ── SCROLLABLE REST OF THE FORM ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                child: Column(
                  children: [
                    // 1. Date & Time Selection Widget
                    _buildDateTimeCard(context),
                    const SizedBox(height: 14),

                    // 2. Services List Widget
                    _buildServicesCard(context),
                    const SizedBox(height: 14),

                    // 3. Notes Box
                    _buildNotesCard(),
                    const SizedBox(height: 14),

                    // 4. Submit Schedule Booking Button Card
                    _buildSubmitCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── HEADER CARD WIDGET: TOP BAR & CLIENT TABS ──
  Widget _buildTopClientCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AppBar Style Header Row
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Schedule Booking',
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // TABS: Existing Client vs New Client
          const Text(
            'Select Client',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _clientMode = 'existing';
                      _showSuggestions = false;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _clientMode == 'existing'
                          ? Colors.white
                          : Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Existing',
                        style: TextStyle(
                          color: _clientMode == 'existing'
                              ? AppColors.purple700
                              : Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _clientMode = 'new';
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _clientMode == 'new'
                          ? Colors.white
                          : Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'New Client',
                        style: TextStyle(
                          color: _clientMode == 'new'
                              ? AppColors.purple700
                              : Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // TOGGLED CONTENT: SEARCH (Existing) OR NAME/PHONE INPUTS (New)
          if (_clientMode == 'existing') ...[
            _buildExistingClientSearch(),
          ] else ...[
            _buildNewClientFields(),
          ],
        ],
      ),
    );
  }

  // ── VIEW WIDGET: EXISTING CLIENT SEARCH TEXTFIELD ──
  Widget _buildExistingClientSearch() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedExistingClient != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white30),
            ),
            child: Row(
              children: [
                const Icon(Icons.person_pin_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Selected: ${_selectedExistingClient!.name} (${_selectedExistingClient!.phone})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedExistingClient = null;
                      _searchController.clear();
                    });
                  },
                  child: const Icon(
                    Icons.cancel,
                    color: Colors.white70,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Input field for searching
        TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search client by name or phone...',
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
            prefixIcon: const Icon(Icons.search, color: Colors.white70, size: 18),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () => _searchController.clear(),
                    child: const Icon(Icons.clear, color: Colors.white70, size: 18),
                  )
                : null,
            filled: true,
            fillColor: Colors.white.withOpacity(0.15),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white, width: 1.5),
            ),
          ),
        ),

        // ── AUTOCOMPLETE MATCHES LIST ──
        if (_showSuggestions && _searchQuery.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Consumer<ClientController>(
              builder: (context, clientCtrl, _) {
                final query = _searchQuery.trim().toLowerCase();
                // Filter matching clients locally for zero-latency autocomplete
                final matches = clientCtrl.clients.where((c) {
                  return c.name.toLowerCase().contains(query) ||
                      c.phone.contains(query);
                }).toList();

                if (matches.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(
                      child: Text(
                        'No matching clients found',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: matches.length,
                  separatorBuilder: (context, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final client = matches[index];
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.purple100,
                        child: Text(
                          client.initial,
                          style: const TextStyle(
                            color: AppColors.purple700,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      title: Text(
                        client.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      subtitle: Text(client.phone),
                      onTap: () {
                        setState(() {
                          _selectedExistingClient = client;
                          _showSuggestions = false;
                          _searchController.text = client.name;
                          FocusScope.of(context).unfocus();
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // ── VIEW WIDGET: NEW CLIENT FORM FIELDS ──
  Widget _buildNewClientFields() {
    return Column(
      children: [
        TextField(
          controller: _newClientNameController,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Client Name',
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
            prefixIcon: const Icon(Icons.person, color: Colors.white70, size: 18),
            filled: true,
            fillColor: Colors.white.withOpacity(0.15),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _newClientPhoneController,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Phone Number',
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
            prefixIcon: const Icon(Icons.phone, color: Colors.white70, size: 18),
            filled: true,
            fillColor: Colors.white.withOpacity(0.15),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ── VIEW WIDGET: DATE & TIME CARD ──
  Widget _buildDateTimeCard(BuildContext context) {
    final dateStr = _selectedDate != null
        ? DateFormat('dd-MM-yyyy').format(_selectedDate!)
        : 'Select Date';
    final timeStr = _selectedTime != null
        ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}'
        : '--:--';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Date & Time',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Date picker field
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Date',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _selectDate(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Time picker field
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Time',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _selectTime(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              timeStr,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Icon(
                              Icons.access_time_rounded,
                              size: 16,
                              color: Colors.black54,
                            ),
                          ],
                        ),
                      ),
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

  // ── VIEW WIDGET: SERVICES LIST CARD ──
  Widget _buildServicesCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Services',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Add service button
              GestureDetector(
                onTap: () => _showServicesPicker(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.purple500,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Add',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_selectedServices.isEmpty) ...[
            // Placeholder: No services selected
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 32,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No services selected',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // List of selected services
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _selectedServices.length,
              separatorBuilder: (context, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = _selectedServices[index];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            if (item.durationMinutes != null || item.duration != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${item.durationMinutes ?? item.duration} mins',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        '₹${item.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.purple500,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedServices.removeAt(index);
                          });
                        },
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            // Totals Row
            Divider(color: Colors.grey.shade200),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Estimation:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  '₹${_selectedServices.fold(0, (sum, item) => sum + item.price.toInt())} (${_selectedServices.fold(0, (sum, item) => sum + (item.durationMinutes ?? item.duration ?? 0))} mins)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.purple700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── VIEW WIDGET: NOTES (OPTIONAL) CARD ──
  Widget _buildNotesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notes (Optional)',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesController,
            maxLines: 3,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
            decoration: InputDecoration(
              hintText: 'Add special instructions...',
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 13,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.purple500, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── VIEW WIDGET: SUBMIT BOOKING BUTTON ──
  Widget _buildSubmitCard() {
    final valid = _isValid();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: valid && !_isSubmitting
              ? const LinearGradient(
                  colors: [AppColors.purple500, Color(0xFF6366F1)],
                )
              : null,
          color: valid && !_isSubmitting ? null : Colors.grey.shade300,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: valid && !_isSubmitting ? _submitBooking : null,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Schedule Booking',
                            style: GoogleFonts.roboto(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
