import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/booking_controller.dart';
import 'package:salon_app/model/booking_model.dart';
import 'package:salon_app/services/holiday_service.dart';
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
    _loadHolidays(_focusedMonth.year);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingController>().fetchBookings();
    });
  }

  Future<void> _loadHolidays(int year) async {
    setState(() => _loadingHolidays = true);
    final holidays = await HolidayService.fetchHolidays(year);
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
                final newMonth = DateTime(
                  _focusedMonth.year,
                  _focusedMonth.month - 1,
                );
                setState(() {
                  _focusedMonth = newMonth;
                });
                if (newMonth.year != oldYear) {
                  _loadHolidays(newMonth.year);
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
                final newMonth = DateTime(
                  _focusedMonth.year,
                  _focusedMonth.month + 1,
                );
                setState(() {
                  _focusedMonth = newMonth;
                });
                if (newMonth.year != oldYear) {
                  _loadHolidays(newMonth.year);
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
                onTap: () => setState(() => _selectedDate = date),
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
                onTap: () => setState(() => _selectedDate = h.date),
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
