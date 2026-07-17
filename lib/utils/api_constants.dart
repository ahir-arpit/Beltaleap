class ApiConstants {
  static const String baseUrl = 'https://beautyleap.onrender.com/api';

  // https://beautyleap.onrender.com/api/auth/me

  // Auth
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String logout = '$baseUrl/auth/logout';

  
  static const String profile = '$baseUrl/auth/me';
  static const String updateProfile = '$baseUrl/auth/me';
  static const String  services = '$baseUrl/services';
  static const String  updatePassword = '$baseUrl/auth/update-password';

  
  static const String dashboardStats = '$baseUrl/dashboard/stats';

  
  static const String monthlyRevenue = '$baseUrl/dashboard/monthly-revenue';
  static const String revenueChart = '$baseUrl/revenue';
  static const String myBusiness = '$baseUrl/auth/my-business';
  static const String business = '$baseUrl/auth/business';
  static const String userprofile = '$baseUrl/profile';
  static const String revenue = '$baseUrl/dashboard/all-revenue';





  
  static const String todayBookings = '$baseUrl/bookings';
  static const String allBookings = '$baseUrl/bookings';
  static const String bookingUrl = '$baseUrl/bookings';
  static const String createBooking = '$baseUrl/bookings';
  static String updateBooking(String id) => '$baseUrl/bookings/$id';
  static String cancelBooking(String id) => '$baseUrl/bookings/$id';

  // Clients
  static const String clients = '$baseUrl/clients';
  static String clientDetail(String id) => '$baseUrl/clients/$id';
  static const String addClient = '$baseUrl/clients';

  // Employees
  static const String employees = '$baseUrl/employees';
  static const String addEmployee = '$baseUrl/employees';

  // Invoices
  static const String invoices = '$baseUrl/invoices';
  static const String createInvoice = '$baseUrl/invoices';
  static String invoicePdf(int id) => '$baseUrl/invoices/$id/pdf';

  // Notifications
  static const String notifications = '$baseUrl/notifications';
}

// https://beautyleap.onrender.com/api/auth/business
// static const String business = '$baseUrl/auth/business';
// https://beautyleap.onrender.com/api/profile
// https://beautyleap.onrender.com/api/dashboard/all-revenue