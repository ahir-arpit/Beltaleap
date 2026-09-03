class DashboardModel {
  final double todayRevenue;
  final double monthlyRevenue;
  final String currentMonth;
  final int totalClients;
  final double rating;
  final int reviewCount;
  final int todayBookings;
  final double percentChange;
  final List<double> revenueChart;

  DashboardModel({
    required this.todayRevenue,
    required this.monthlyRevenue,
    required this.currentMonth,
    required this.totalClients,
    required this.rating,
    required this.reviewCount,
    required this.todayBookings,
    required this.percentChange,
    required this.revenueChart,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      todayRevenue:   (json['total'] ?? json['todayRevenue'] ?? json['today'] ?? 0).toDouble(),
      monthlyRevenue: (json['monthlyRevenue'] ?? json['revenue'] ?? 0).toDouble(),
      currentMonth:   _monthName(json['month'] ?? DateTime.now().month),
      totalClients:   json['totalClients'] ?? 0,
      rating:         (json['averageRating'] ?? 0.0).toDouble(),
      reviewCount:    json['totalReviews'] ?? 0,
      todayBookings:  (json['todayBookings'] ?? json['todayCount'] ?? json['today'] ?? 0) is num
          ? (json['todayBookings'] ?? json['todayCount'] ?? json['today'] ?? 0).toInt()
          : 0,
      percentChange:  (json['growth'] ?? json['bookingsGrowth'] ?? 0.0).toDouble(),
      revenueChart: List<double>.from(
        (json['chartData'] ?? json['revenueChart'] ?? List.filled(10, 0))
            .map((v) => (v as num).toDouble()),
      ),
    );
  }

  factory DashboardModel.empty() => DashboardModel(
    todayRevenue:   0,
    monthlyRevenue: 0,
    currentMonth:   'May',
    totalClients:   0,
    rating:         0.0,
    reviewCount:    0,
    todayBookings:  0,
    percentChange:  0.0,
    revenueChart:   List.filled(10, 0.0),
  );

  static String _monthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }
}