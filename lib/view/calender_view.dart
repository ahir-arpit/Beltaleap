import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:salon_app/controller/booking_controller.dart';
import 'package:salon_app/model/booking_model.dart';
import 'package:salon_app/model/holiday_model.dart';
import 'package:salon_app/model/growth_tips_model.dart';
import 'package:salon_app/services/holiday_service.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/setting_scrreen.dart';
import 'package:salon_app/view/shop_screen.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/view/schedule_booking_view.dart';

import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/view/home_view.dart'; // adjust path if HomeView lives elsewhere

class CalendarView extends StatefulWidget {
  final int initialSelectedIndex;
  const CalendarView({super.key, this.initialSelectedIndex = 1});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  late int _selectedTab;
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  List<HolidayModel> _holidays = [];
  bool _loadingHolidays = false;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSelectedIndex;
    _loadHolidays(_focusedMonth.year, month: _focusedMonth.month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingController>().fetchBookings();
    });
  }

  Future<void> _loadHolidays(int year, {int? month}) async {
    setState(() => _loadingHolidays = true);
    final holidays = await HolidayService.fetchHolidays(year, month: month);
    if (mounted) {
      setState(() {
        _holidays = holidays;
        _loadingHolidays = false;
      });
    }
  }

  HolidayModel? _holidayForDay(DateTime date) {
    try {
      return _holidays.firstWhere(
        (h) =>
            h.date.year == date.year &&
            h.date.month == date.month &&
            h.date.day == date.day,
      );
    } catch (_) {
      return null;
    }
  }

  List<HolidayModel> _holidaysForFocusedMonth() {
    return _holidays
        .where(
          (h) =>
              h.date.year == _focusedMonth.year &&
              h.date.month == _focusedMonth.month,
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  // ── Helpers ───────────────────────────────────────────────
  List<DateTime?> _buildCalendarDays() {
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final startWeekday = firstDay.weekday % 7; // Sun=0

    final List<DateTime?> days = List.filled(
      startWeekday,
      null,
      growable: true,
    ); // ✅ Growable
    for (int i = 1; i <= daysInMonth; i++) {
      days.add(DateTime(_focusedMonth.year, _focusedMonth.month, i));
    }
    return days;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isToday(DateTime date) => _isSameDay(date, DateTime.now());

  // Bookings for a specific day
  List<BookingModel> _bookingsForDay(
    List<BookingModel> bookings,
    DateTime date,
  ) {
    return bookings.where((b) => _isSameDay(b.date, date)).toList();
  }

  // Bookings for selected date
  List<BookingModel> _selectedDateBookings(List<BookingModel> bookings) {
    return _bookingsForDay(bookings, _selectedDate);
  }

  String _monthLabel() {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[_focusedMonth.month - 1]} ${_focusedMonth.year}';
  }

  String _selectedDateLabel() {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${days[_selectedDate.weekday - 1]}, '
        '${months[_selectedDate.month - 1]} '
        '${_selectedDate.day}, ${_selectedDate.year}';
  }

  // Badge color by status
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'scheduled':
        return Colors.teal;
      case 'completed':
        return Colors.purple;
      case 'cancelled':
        return Colors.redAccent;
      default:
        return Colors.blue;
    }
  }

  // Client initial
  String _initial(String name) {
    final parts = name.trim().split(' ');
    return parts.map((e) => e.isEmpty ? '' : e[0]).take(2).join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFB57BEE),
      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedTab,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeView()),
              );
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CalendarView()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ClientsView()),
              );
              break;
            case 3:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canUseAIMentor,
                  adminControl: AdminControls.aiMentor,
                  deniedMessage: 'You do not have permission to use AI Mentor',
                  disabledMessage: 'AI Mentor has been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const AiMentorScreen(initialSelectedIndex: 3),
                ),
              );
              break;
            case 4:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canAccessShop,
                  deniedMessage:
                      'You do not have permission to access the shop',
                  disabledMessage: 'Shop access has been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => ShopController(),
                    child: const ShopScreen(),
                  ),
                ),
              );
              break;
            case 5:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              break;
          }
        },
      ),
      body: Consumer<BookingController>(
        builder: (context, ctrl, _) {
          final bookings = ctrl.bookings;
          final selectedBookings = _selectedDateBookings(bookings);

          return SafeArea(
            bottom: false,
            top: true,
            child: Column(
              children: [
                // ✅ NEW: Header row — Calendar title + Book button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Calendar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ScheduleBookingView(),
                            ),
                          ).then((_) {
                            // Booking ban ne ke baad list refresh ho jaaye
                            context.read<BookingController>().fetchBookings();
                          });
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Book'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(
                            0xFF6D28D9,
                          ), // purple text
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // ── Scrollable content ─────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
                    child: Column(
                      children: [
                        // Calendar card
                        _buildCalendarCard(bookings),
                        const SizedBox(height: 16),

                        // Selected date bookings
                        _buildDayBookings(ctrl, selectedBookings),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Top header ────────────────────────────────────────────

  // ── Calendar card ─────────────────────────────────────────
  Widget _buildCalendarCard(List<BookingModel> bookings) {
    final days = _buildCalendarDays();
    const weekDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFF6D28D9), Color(0xFF4C1D95)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navBtn(Icons.chevron_left, () {
                final oldYear = _focusedMonth.year;
                final oldMonth = _focusedMonth.month;
                final newMonth = DateTime(
                  _focusedMonth.year,
                  _focusedMonth.month - 1,
                );
                setState(() {
                  _focusedMonth = newMonth;
                });
                if (newMonth.year != oldYear || newMonth.month != oldMonth) {
                  _loadHolidays(newMonth.year, month: newMonth.month);
                }
              }),
              Text(
                _monthLabel(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _navBtn(Icons.chevron_right, () {
                final oldYear = _focusedMonth.year;
                final oldMonth = _focusedMonth.month;
                final newMonth = DateTime(
                  _focusedMonth.year,
                  _focusedMonth.month + 1,
                );
                setState(() {
                  _focusedMonth = newMonth;
                });
                if (newMonth.year != oldYear || newMonth.month != oldMonth) {
                  _loadHolidays(newMonth.year, month: newMonth.month);
                }
              }),
            ],
          ),
          const SizedBox(height: 16),

          // Weekday labels
          Row(
            children: weekDays.map((d) {
              return Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // Calendar days grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1,
            ),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final date = days[index];
              if (date == null) return const SizedBox();

              final isToday = _isToday(date);
              final isSelected = _isSameDay(date, _selectedDate);
              final dayBookings = _bookingsForDay(bookings, date);
              final hasBookings = dayBookings.isNotEmpty;
              final holiday = _holidayForDay(date);

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedDate = date);
                  if (holiday != null) {
                    _showHolidayTipsModal(context, holiday);
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : isToday
                        ? Colors.white.withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF6D28D9)
                              : Colors.white.withOpacity(0.9),
                          fontWeight: isSelected || isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                      if (hasBookings) ...[
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade400,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${dayBookings.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      if (holiday != null)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: const BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          _buildHolidaysThisMonth(),
        ],
      ),
    );
  }

  Widget _buildHolidaysThisMonth() {
    if (_loadingHolidays) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: SizedBox(
          height: 20,
          child: LinearProgressIndicator(color: Colors.white54),
        ),
      );
    }

    final holidays = _holidaysForFocusedMonth();
    if (holidays.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Text(
          'Holidays this month',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: holidays.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final h = holidays[i];
              final dayStr = h.date.day.toString();
              final isSelected = _isSameDay(h.date, _selectedDate);

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedDate = h.date);
                  _showHolidayTipsModal(context, h);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.black.withOpacity(0.4)
                        : Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? Colors.white.withOpacity(0.7)
                          : Colors.white.withOpacity(0.1),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        h.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w900 : FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dayStr,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.white.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  // ── Day bookings section ──────────────────────────────────
  Widget _buildDayBookings(
    BookingController ctrl,
    List<BookingModel> bookings,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedDateLabel(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (bookings.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${bookings.length} booking${bookings.length > 1 ? 's' : ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Loading
          if (ctrl.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          // No bookings
          else if (bookings.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: Colors.white.withOpacity(0.5),
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No bookings for this date',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          // Booking cards
          else
            ...bookings.map((booking) => _buildBookingCard(booking)),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking) {
    final serviceNames = booking.services.isEmpty
        ? 'No Service'
        : booking.services.map((s) => s.name).join(', ');

    final statusColor = _statusColor(booking.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7C3AED).withOpacity(0.8),
            const Color(0xFF6D28D9).withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              _initial(booking.client.name),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.client.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  serviceNames,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Time + Status + Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                booking.time,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking.status[0].toUpperCase() + booking.status.substring(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '₹${booking.totalPrice}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _showHolidayTipsModal(BuildContext context, HolidayModel holiday) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF6D28D9),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _HolidayTipsSheet(holiday: holiday),
  );
}

class _HolidayTipsSheet extends StatefulWidget {
  final HolidayModel holiday;
  const _HolidayTipsSheet({required this.holiday});

  @override
  State<_HolidayTipsSheet> createState() => _HolidayTipsSheetState();
}

class _HolidayTipsSheetState extends State<_HolidayTipsSheet> {
  GrowthTipsModel? _tips;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final tips = await HolidayService().fetchGrowthTips(widget.holiday);
      if (mounted) {
        setState(() {
          _tips = tips;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  String _shareText() {
    if (_tips == null) return 'Holiday: ${widget.holiday.name} (${widget.holiday.isoDate})';
    final b = StringBuffer('🎉 AI Growth Tips for ${widget.holiday.name} (${widget.holiday.isoDate})\n\n');

    if (_tips!.quickTip != null) {
      b.writeln('${_tips!.quickTip!.emoji} ${_tips!.quickTip!.title}');
      b.writeln(_tips!.quickTip!.tip);
      if (_tips!.quickTip!.highlight.isNotEmpty) {
        b.writeln('✨ ${_tips!.quickTip!.highlight}');
      }
      b.writeln();
    }

    if (_tips!.pricingStrategy != null) {
      b.writeln('💰 ${_tips!.pricingStrategy!.title}');
      if (_tips!.pricingStrategy!.tip.isNotEmpty) {
        b.writeln(_tips!.pricingStrategy!.tip);
      }
      for (final bundle in _tips!.pricingStrategy!.bundles) {
        b.writeln('• ${bundle.name} — ${bundle.services} | Price: ${bundle.price} (${bundle.savings})');
      }
      b.writeln();
    }

    if (_tips!.newCustomerOffers.isNotEmpty) {
      b.writeln('🆕 New Customer Offers:');
      for (final o in _tips!.newCustomerOffers) {
        b.writeln('• $o');
      }
      b.writeln();
    }

    if (_tips!.vipLoyaltyOffers.isNotEmpty) {
      b.writeln('⭐ VIP Loyalty Offers:');
      for (final o in _tips!.vipLoyaltyOffers) {
        b.writeln('• $o');
      }
      b.writeln();
    }

    if (_tips!.socialMediaGrowth != null) {
      b.writeln('📱 Social Media Ideas:');
      for (final c in _tips!.socialMediaGrowth!.captionSuggestions) {
        b.writeln('"$c"');
      }
      if (_tips!.socialMediaGrowth!.hashtags.isNotEmpty) {
        b.writeln('\n${_tips!.socialMediaGrowth!.hashtags.join(' ')}');
      }
    }

    if (_tips!.slotsMessage.isNotEmpty) {
      b.writeln('\n📢 ${_tips!.slotsMessage}');
    }

    return b.toString();
  }

  Future<void> _shareOnWhatsApp() async {
    final text = _shareText();
    final url = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch WhatsApp: $e')),
        );
      }
    }
  }

  void _copyText() {
    Clipboard.setData(ClipboardData(text: _shareText()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Growth Tips copied to clipboard! 📋'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(widget.holiday.date);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF6D28D9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Top Drag Handle
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(16),
                children: [
                  // Header section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.white24,
                        radius: 20,
                        child: Icon(Icons.event, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.holiday.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formattedDate,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            if (widget.holiday.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.holiday.description,
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            if (widget.holiday.type.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                children: widget.holiday.type
                                    .map((t) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            t,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 16),

                  // Loading / Error / Content states
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(height: 12),
                            Text(
                              'Generating AI Growth Tips...',
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.error_outline, color: Colors.redAccent.shade100, size: 36),
                          const SizedBox(height: 8),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _loading = true;
                                _error = null;
                              });
                              _load();
                            },
                            icon: const Icon(Icons.refresh, size: 16),
                            label: const Text('Retry AI Generation'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white24,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (_tips != null) ...[
                    // Quick Business Tip Card
                    if (_tips!.quickTip != null)
                      _sectionCard(
                        '${_tips!.quickTip!.emoji} ${_tips!.quickTip!.title}',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tips!.quickTip!.tip,
                              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                            ),
                            if (_tips!.quickTip!.highlight.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '✨ ${_tips!.quickTip!.highlight}',
                                style: const TextStyle(color: Colors.amberAccent, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ],
                        ),
                      ),

                    // Pricing Strategy Card
                    if (_tips!.pricingStrategy != null)
                      _sectionCard(
                        '💰 ${_tips!.pricingStrategy!.title}',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_tips!.pricingStrategy!.tip.isNotEmpty) ...[
                              Text(
                                _tips!.pricingStrategy!.tip,
                                style: const TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
                              ),
                              const SizedBox(height: 8),
                            ],
                            ..._tips!.pricingStrategy!.bundles.map(
                              (b) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            b.name,
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                          if (b.services.isNotEmpty)
                                            Text(
                                              b.services,
                                              style: const TextStyle(color: Colors.white54, fontSize: 11),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          b.price,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                        if (b.savings.isNotEmpty)
                                          Text(
                                            b.savings,
                                            style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.w600),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // New Customer Attraction Card
                    if (_tips!.newCustomerOffers.isNotEmpty)
                      _sectionCard(
                        '🆕 New Customer Attraction',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _tips!.newCustomerOffers
                              .map(
                                (o) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text('• $o', style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3)),
                                ),
                              )
                              .toList(),
                        ),
                      ),

                    // VIP Loyalty Offers Card
                    if (_tips!.vipLoyaltyOffers.isNotEmpty)
                      _sectionCard(
                        '⭐ VIP Loyalty Offers',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _tips!.vipLoyaltyOffers
                              .map(
                                (o) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text('• $o', style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3)),
                                ),
                              )
                              .toList(),
                        ),
                      ),

                    // Social Media Growth Card
                    if (_tips!.socialMediaGrowth != null)
                      _sectionCard(
                        '📱 Social Media Growth',
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_tips!.socialMediaGrowth!.reelIdeas.isNotEmpty) ...[
                              const Text('Reel Ideas:', style: TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              ..._tips!.socialMediaGrowth!.reelIdeas.map((r) => Text('• $r', style: const TextStyle(color: Colors.white70, fontSize: 12))),
                              const SizedBox(height: 8),
                            ],
                            if (_tips!.socialMediaGrowth!.captionSuggestions.isNotEmpty) ...[
                              const Text('Caption Suggestions:', style: TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              ..._tips!.socialMediaGrowth!.captionSuggestions.map(
                                (c) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text('"$c"', style: const TextStyle(color: Colors.white, fontSize: 12, fontStyle: FontStyle.italic)),
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                            if (_tips!.socialMediaGrowth!.hashtags.isNotEmpty)
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: _tips!.socialMediaGrowth!.hashtags
                                    .map(
                                      (h) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.25),
                                          ),
                                        ),
                                        child: Text(
                                          h,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                          ],
                        ),
                      ),

                    // Gradient Slots Message / CTA Container
                    if (_tips!.slotsMessage.isNotEmpty || _tips!.bookingCtaText.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEC4899), Color(0xFF9333EA)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Column(
                          children: [
                            if (_tips!.bookingCtaText.isNotEmpty)
                              Text(
                                _tips!.bookingCtaText,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            if (_tips!.slotsMessage.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                _tips!.slotsMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),

            // Action Buttons Footer (Web Design Matching)
            if (!_loading && _tips != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        // WhatsApp Button (Green)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _shareOnWhatsApp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 16),
                            label: const Text(
                              'WhatsApp',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Copy Button (Translucent Outline)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _copyText,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white54),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.copy, size: 16, color: Colors.white),
                            label: const Text(
                              'Copy',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Team Button (Blue)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showTeamEmployeePickerModal(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3B82F6),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.people, color: Colors.white, size: 16),
                            label: const Text(
                              'Team',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Close Button
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.12),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Close',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showTeamEmployeePickerModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'SELECT EMPLOYEE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF64748B),
                        letterSpacing: 0.5,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(dialogCtx),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  child: FutureBuilder<List<dynamic>>(
                    future: ApiService.fetchEmployees(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: CircularProgressIndicator(color: Color(0xFF6D28D9)),
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text(
                              'Failed to load employees',
                              style: TextStyle(color: Colors.red.shade400, fontSize: 13),
                            ),
                          ),
                        );
                      }
                      final employees = snapshot.data ?? [];
                      if (employees.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text(
                              'No employees found',
                              style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: employees.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        itemBuilder: (ctx, index) {
                          final emp = Map<String, dynamic>.from(employees[index] as Map);
                          final name = emp['name']?.toString() ?? 'Employee';
                          final role = emp['role']?.toString() ?? emp['staffType']?.toString() ?? 'staff';
                          final phone = emp['phone']?.toString() ?? emp['mobile']?.toString() ?? '';
                          final initial = name.isNotEmpty ? name[0].toUpperCase() : 'E';

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFFF3E8FF),
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  color: Color(0xFF7C3AED),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            subtitle: Text(
                              phone.isNotEmpty ? '$role • $phone' : role,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            trailing: InkWell(
                              onTap: () {
                                Navigator.pop(dialogCtx);
                                _sendToEmployeeWhatsApp(phone, name);
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF25D366),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chat,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _sendToEmployeeWhatsApp(String phone, String name) async {
    final text = _shareText();
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final urlStr = cleanPhone.isNotEmpty
        ? 'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(text)}'
        : 'https://wa.me/?text=${Uri.encodeComponent(text)}';
    final url = Uri.parse(urlStr);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open WhatsApp for $name: $e')),
        );
      }
    }
  }

  Widget _sectionCard(String title, Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      );
}
