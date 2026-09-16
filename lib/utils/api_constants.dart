import 'dart:io';

class ApiConstants {
  static const String baseUrl = 'https://beautyleap.onrender.com/api';

  static final Map<String, bool> _localFileCache = <String, bool>{};
  static final Set<String> _failedImageUrls = <String>{};

  static bool isImageFailed(String? path) {
    if (path == null || path.trim().isEmpty) return true;
    final trimmed = path.trim().replaceAll('\\', '/');
    return _failedImageUrls.contains(trimmed);
  }

  static void markImageFailed(String? path) {
    if (path != null && path.trim().isNotEmpty) {
      final trimmed = path.trim().replaceAll('\\', '/');
      _failedImageUrls.add(trimmed);
    }
  }

  static String imageUrl(String? path) {
    if (path == null || path.trim().isEmpty) {
      return '';
    }
    final trimmed = path.trim().replaceAll('\\', '/');
    if (_failedImageUrls.contains(trimmed)) {
      return '';
    }
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('data:')) {
      return trimmed;
    }

    // Fast-path backend relative paths to skip unnecessary disk I/O
    if (trimmed.startsWith('/uploads') ||
        trimmed.startsWith('uploads/') ||
        trimmed.startsWith('/images') ||
        trimmed.startsWith('images/')) {
      final domain = baseUrl.replaceAll('/api', '');
      return trimmed.startsWith('/') ? '$domain$trimmed' : '$domain/$trimmed';
    }

    // Cache local file existence check to eliminate blocking main-thread I/O during list scrolling
    if (_localFileCache.containsKey(path)) {
      if (_localFileCache[path] == true) {
        return path;
      }
    } else {
      try {
        final exists = File(path).existsSync();
        if (_localFileCache.length > 500) {
          _localFileCache.clear();
        }
        _localFileCache[path] = exists;
        if (exists) {
          return path;
        }
      } catch (_) {
        _localFileCache[path] = false;
      }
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
  static const String updateLanguage = '$baseUrl/auth/language';

  static const String profile = '$baseUrl/auth/me';
  static const String updateProfile = '$baseUrl/auth/me';
  static const String services = '$baseUrl/services';
  static String updateService(String id) => '$baseUrl/services/$id';
  static String deleteService(String id) => '$baseUrl/services/$id';
  static const String updatePassword = '$baseUrl/auth/update-password';

  static const String dashboardStats = '$baseUrl/dashboard/stats';
  static String dashboardRevenue(String filter) =>
      '$baseUrl/dashboard/revenue?filter=$filter';

  static const String monthlyRevenue = '$baseUrl/dashboard/monthly-revenue';
  static const String companyAgentDashboard = '$baseUrl/salesperson/dashboard';
  static const String revenueChart = '$baseUrl/revenue';
  static const String myBusiness = '$baseUrl/auth/my-business';
  static const String business = '$baseUrl/auth/business';
  static const String businessSettings = '$baseUrl/business/settings';
  static const String userprofile = '$baseUrl/profile';
  static const String uploadProfileImage = '$baseUrl/profile/upload-image';
  static const String revenue = '$baseUrl/dashboard/all-revenue';

  static const String todayBookings = '$baseUrl/bookings';
  static const String registerOwner = '$baseUrl/referral/register-owner';
  static const String myReferrals = '$baseUrl/referral/my-referrals';
  static const String paymentCollection = '$baseUrl/referral/payment-collection';
  static String referralPaymentHistory(String referralId) =>
      '$baseUrl/referral/payment-collection/referral/$referralId';
  static String ownerOffers({String status = 'active', int limit = 5}) =>
      '$baseUrl/offers/owner?status=$status&limit=$limit';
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
  static const String homeServiceRequests = '$baseUrl/home-service-requests/owner';
  static String updateHomeServiceStatus(String id) =>
      '$baseUrl/home-service-requests/$id/status';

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
  static String clientInvoices(String clientId) =>
      '$baseUrl/invoices/client/$clientId';
  static String recordPartialPayment(String id) =>
      '$baseUrl/invoices/$id/partial-payment';
  static String invoicePdf(int id) => '$baseUrl/invoices/$id/pdf';

  // Notifications
  static const String notifications = '$baseUrl/notifications';

  // AI Chat
  static const String aiChat = '$baseUrl/ai/chat';
  static const String aiChatHistory = '$baseUrl/ai/chat-history';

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

  static String updateOrderStatus(String id) =>
      '$baseUrl/shop/orders/$id/status';

  // Shop Items
  static String exploreShopItems({String type = 'all'}) {
    final selectedType = type.isEmpty ? 'all' : type.toLowerCase();
    return '$baseUrl/shop/explore/all?type=$selectedType';
  }

  static String myShopItems({String? type, bool? isActive}) {
    final params = <String>[];
    final selectedType = (type == null || type.isEmpty)
        ? 'all'
        : type.toLowerCase();
    params.add('type=$selectedType');
    if (isActive != null) {
      params.add('isActive=$isActive');
    }
    return '$baseUrl/shop?${params.join('&')}';
  }

  static String shopItems({String? type, bool? isActive}) =>
      myShopItems(type: type, isActive: isActive);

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
  static const String createTicketEndpoint = '$baseUrl/support/tickets';
  static const String adminSupportTickets = '$baseUrl/admin/support/tickets';
  static const String adminSupport = '$baseUrl/admin/support/tickets';
  static String adminSupportById(String id) => '$baseUrl/admin/support/tickets/$id';
  static String adminSupportStatus(String id) =>
      '$baseUrl/admin/support/tickets/$id/status';
  static String adminSupportTicketStatus(String id) =>
      '$baseUrl/admin/support/tickets/$id/status';
  static String supportTicketById(String id) => '$baseUrl/support/tickets/$id';
  static String supportTicketResponse(String id) =>
      '$baseUrl/support/tickets/$id/response';

  // Support Team Endpoints
  static const String supportTeamStats = '$baseUrl/support-team/stats';
  static String supportTeamTickets({String? status}) {
    if (status == null || status.isEmpty || status.toLowerCase() == 'all') {
      return '$baseUrl/support-team/tickets';
    }
    return '$baseUrl/support-team/tickets?status=${status.toLowerCase()}';
  }
  static String supportTeamLockTicket(String ticketId) =>
      '$baseUrl/support-team/tickets/$ticketId/lock';

  // Holidays
  static String holidaysByMonth({required int year, required int month, String country = 'IN'}) =>
      '$baseUrl/holidays/month?year=$year&month=$month&country=$country';
  static String holidaysByYear({required int year, String country = 'IN'}) =>
      '$baseUrl/holidays/year?year=$year&country=$country';
  static const String aiGrowthTips = '$baseUrl/ai/growth-tips';

  // Subscriptions & Coupons
  static const String subscriptionPlans = '$baseUrl/subscription-plans';
  static const String subscription = '$baseUrl/subscription';
  static const String coupons = '$baseUrl/coupons';
  static String couponDetail(String id) => '$baseUrl/coupons/$id';
  static const String couponUsageLogs = '$baseUrl/coupons/logs/usage';
  static const String validateCoupon = '$baseUrl/coupons/validate';
  static const String activateFreeTrial =
      '$baseUrl/subscription-activation/activate-free';
  static const String redeemExtraDays =
      '$baseUrl/subscription-activation/redeem-days';

  // Admin Dashboard, User & Salon Endpoints
  static const String adminStats = '$baseUrl/admin/stats';
  static const String adminUsers = '$baseUrl/admin/users';
  static const String adminSalons = '$baseUrl/admin/salons';
  static const String aiCurrentMonthStats = '$baseUrl/ai/current-month-stats';

  static const String adminSubscriptionPayments =
      '$baseUrl/admin/subscription-payments';
  static const String subscriptionPaymentsAll =
      '$baseUrl/subscription/payments/all';
  static const String adminPaymentCollections =
      '$baseUrl/admin/payment-collections';
  static String subscriptionActivation(String collectionId) =>
      '$baseUrl/subscription-activation/$collectionId';
  static String subscriptionByOwner(String ownerId) =>
      '$baseUrl/subscription/by-owner/$ownerId';

  // Token Usage & Analytics Endpoints
  static const String tokenUsage = '$baseUrl/admin/token-usage';
  static const String tokenEndpoints = '$baseUrl/admin/token-usage/endpoints';
  static String tokenOwnerUsage(String ownerId) =>
      '$baseUrl/admin/token-usage/owners/$ownerId';
  static String paymentHistoryByOwner(String ownerId) =>
      '$baseUrl/subscription/payments/by-owner/$ownerId';
  static String adminControls(String userId) =>
      '$baseUrl/admin-controls/$userId';
  static String toggleUserStatus(String userId) =>
      '$baseUrl/admin/users/$userId/toggle-status';
  static String adminUserDetail(String userId) =>
      '$baseUrl/admin/users/$userId';
  static String adminSalonDetail(String salonId) =>
      '$baseUrl/admin/salons/$salonId';
  static String adminSalonStatus(String salonId) =>
      '$baseUrl/admin/salons/$salonId/status';

  // Agent / Staff Management & Team Performance Endpoints
  static const String adminRegisterAgentStaff =
      '$baseUrl/admin/register-agent-staff';
  static const String adminAgentsStaff = '$baseUrl/admin/agents-staff';
  static const String teamPerformance = '$baseUrl/admin/team-performance';
  static const String commissionConfigEmployees =
      '$baseUrl/commission-config/employees';
  static const String assignArea = '$baseUrl/admin/assign-area';
  static const String agentsWithAreas = '$baseUrl/admin/agents-with-areas';
  static String memberPerformance(String userId) =>
      '$baseUrl/admin/team-performance/$userId';
  static String memberPerformanceFull(String userId) =>
      '$baseUrl/admin/team-performance/$userId/full';
  static String areaHistory(String userId) =>
      '$baseUrl/admin/area-history/$userId';
  static String adminChangeUserPassword(String userId) =>
      '$baseUrl/admin/users/$userId/password';
  static String adminAssignArea(String userId) =>
      '$baseUrl/admin/agents-staff/$userId/area';

  // Announcements Endpoints
  static const String adminAnnouncements = '$baseUrl/announcements/admin/all';
  static const String announcements = '$baseUrl/announcements';
  static String announcementDetail(String id) => '$baseUrl/announcements/$id';

  // Admin Subscription Management Endpoints
  static const String adminNotifications = '$baseUrl/admin/notifications';
  static const String subscriptionUsersAll = '$baseUrl/subscription/users/all';
  static String addSubscription(String userId) =>
      '$baseUrl/subscription/admin/add-subscription/$userId';
  static String pauseSubscription(String userId) =>
      '$baseUrl/subscription/admin/pause-subscription/$userId';
  static String resumeSubscription(String userId) =>
      '$baseUrl/subscription/admin/resume-subscription/$userId';
  static String addExtraDays(String userId) =>
      '$baseUrl/subscription/admin/add-extra-days/$userId';
  static String subscriptionByO0wner(String ownerId) =>
      '$baseUrl/subscription/by-owner/$ownerId';

  // Subscription Plans Endpoints
  static const String seedSubscriptionPlans = '$baseUrl/subscription-plans/seed';
  static String subscriptionPlanDetail(String planId) =>
      '$baseUrl/subscription-plans/$planId';

  // Subscription Audit Logs Endpoint
  static String subscriptionAuditLogs({String? actionType}) {
    if (actionType == null ||
        actionType.isEmpty ||
        actionType.toLowerCase() == 'all') {
      return '$baseUrl/subscription/audit-logs/all';
    }
    return '$baseUrl/subscription/audit-logs/all?actionType=${Uri.encodeComponent(actionType)}';
  }

  // AI Offers Endpoints
  static const String aiRecommendedOffers = '$baseUrl/ai/recommended-offers';
  static const String aiPersonalizedOffer = '$baseUrl/ai/personalized-offer';
  static const String aiGenerateMessage = '$baseUrl/ai/generate-message';
}

// https://beautyleap.onrender.com/api/auth/business
// static const String business = '$baseUrl/auth/business';
// https://beautyleap.onrender.com/api/profile
// https://beautyleap.onrender.com/api/dashboard/all-revenue
