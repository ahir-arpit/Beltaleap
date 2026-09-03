class ApiConstants {
  static const String baseUrl = 'https://beautyleap.onrender.com/api';

  static String imageUrl(String? path) {
    if (path == null || path.trim().isEmpty) {
      return '';
    }
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final domain = baseUrl.replaceAll('/api', '');
    if (trimmed.startsWith('/')) {
      return '$domain$trimmed';
    }
    return '$domain/$trimmed';
  }

  // Auth
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String logout = '$baseUrl/auth/logout';

  static const String profile = '$baseUrl/auth/me';
  static const String updateProfile = '$baseUrl/auth/me';
  static const String services = '$baseUrl/services';
  static const String updatePassword = '$baseUrl/auth/update-password';

  static const String dashboardStats = '$baseUrl/dashboard/stats';
  static String dashboardRevenue(String filter) =>
      '$baseUrl/dashboard/revenue?filter=$filter';

  static const String monthlyRevenue = '$baseUrl/dashboard/monthly-revenue';
  static const String revenueChart = '$baseUrl/revenue';
  static const String myBusiness = '$baseUrl/auth/my-business';
  static const String business = '$baseUrl/auth/business';
  static const String businessSettings = '$baseUrl/business/settings';
  static const String userprofile = '$baseUrl/profile';
  static const String uploadProfileImage = '$baseUrl/profile/upload-image';
  static const String revenue = '$baseUrl/dashboard/all-revenue';

  static const String todayBookings = '$baseUrl/bookings';
  static const String allBookings = '$baseUrl/bookings';
  static const String bookingUrl = '$baseUrl/bookings';
  static const String createBooking = '$baseUrl/bookings';
  static String updateBookingStatus(String id) =>
      '$baseUrl/bookings/$id/status';
  static String deleteBooking(String id) => '$baseUrl/bookings/$id';

  // Booking Requests
  static const String bookingRequests = '$baseUrl/booking-requests';
  static String acceptBookingRequest(String id) =>
      '$baseUrl/booking-requests/$id/accept';
  static String rejectBookingRequest(String id) =>
      '$baseUrl/booking-requests/$id/reject';
  static String updateBooking(String id) => '$baseUrl/bookings/$id';
  static String cancelBooking(String id) => '$baseUrl/bookings/$id';

  // Home Service Requests
  static const String homeServiceRequests = '$baseUrl/home-service-requests';
  static String updateHomeServiceStatus(String id) =>
      '$baseUrl/home-service-requests/$id';

  // Clients
  static const String clients = '$baseUrl/clients';
  static String clientDetail(String id) => '$baseUrl/clients/$id';
  static String updateClient(String id) => '$baseUrl/clients/$id';
  static const String addClient = '$baseUrl/clients';

  // Employees
  static const String employees = '$baseUrl/employees';
  static const String addEmployee = '$baseUrl/employees';

  // Invoices
  static const String invoices = '$baseUrl/invoices';
  static const String createInvoice = '$baseUrl/invoices';
  static String clientInvoices(String clientId) => '$baseUrl/invoices/client/$clientId';
  static String recordPartialPayment(String id) => '$baseUrl/invoices/$id/partial-payment';
  static String invoicePdf(int id) => '$baseUrl/invoices/$id/pdf';

  // Notifications
  static const String notifications = '$baseUrl/notifications';

  // AI Chat
  static const String aiChat = '$baseUrl/ai/chat';

  // Portfolio
  static const String portfolio = '$baseUrl/portfolio';
  static const String portfolioReel = '$baseUrl/portfolio/reel';
  static String portfolioDetail(String id) => '$baseUrl/portfolio/$id';

  // Reviews
  static const String reviews = '$baseUrl/reviews';
  static String reviewDetail(String id) => '$baseUrl/reviews/$id';

  // Shop Orders
  static String receivedOrders(String? status) {
    if (status == null || status.isEmpty || status.toLowerCase() == 'all') {
      return '$baseUrl/shop/orders/received';
    }
    return '$baseUrl/shop/orders/received?status=${status.toLowerCase()}';
  }
  static String updateOrderStatus(String id) => '$baseUrl/shop/orders/$id/status';

  // Shop Items
  static String shopItems({String? type, bool? isActive}) {
    final params = <String>[];
    final selectedType = (type == null || type.isEmpty) ? 'all' : type.toLowerCase();
    params.add('type=$selectedType');
    if (isActive != null) {
      params.add('isActive=$isActive');
    }
    return '$baseUrl/shop?${params.join('&')}';
  }
  static const String createShopItem = '$baseUrl/shop';
  static String updateShopItem(String id) => '$baseUrl/shop/$id';
  static String deleteShopItem(String id) => '$baseUrl/shop/$id';
  static String toggleShopItemStatus(String id) => '$baseUrl/shop/$id/toggle';

  // Cart
  static const String cart = '$baseUrl/shop/cart';
  static String updateCartItem(String id) => '$baseUrl/shop/cart/$id';
  static String deleteCartItem(String id) => '$baseUrl/shop/cart/$id';

  // Buyer Orders History
  static String myOrders(String? status) {
    if (status == null || status.isEmpty || status.toLowerCase() == 'all') {
      return '$baseUrl/shop/orders';
    }
    return '$baseUrl/shop/orders?status=${status.toLowerCase()}';
  }

  // Support Tickets
  static const String supportTickets = '$baseUrl/support/tickets';
  static String supportTicketById(String id) => '$baseUrl/support/tickets/$id';
  static String supportTicketResponse(String id) => '$baseUrl/support/tickets/$id/response';

  // Subscriptions & Coupons
  static const String subscriptionPlans = '$baseUrl/subscription-plans';
  static const String subscription = '$baseUrl/subscription';
  static const String validateCoupon = '$baseUrl/coupons/validate';
  static const String activateFreeTrial = '$baseUrl/subscription-activation/activate-free';
  static const String redeemExtraDays = '$baseUrl/subscription-activation/redeem-days';
}

// https://beautyleap.onrender.com/api/auth/business
// static const String business = '$baseUrl/auth/business';
// https://beautyleap.onrender.com/api/profile
// https://beautyleap.onrender.com/api/dashboard/all-revenue
