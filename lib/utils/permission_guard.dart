import 'package:salon_app/model/user_model.dart';

/// All 22 Role Permissions defined in Beautyleap Documentation
class AppPermissions {
  static const canViewBookings = 'canViewBookings';
  static const canAddClient = 'canAddClient';
  static const canEditClient = 'canEditClient';
  static const canDeleteClient = 'canDeleteClient';
  static const canPromoteClient = 'canPromoteClient';
  static const canBillClient = 'canBillClient';
  static const canManageReviews = 'canManageReviews';
  static const canViewMonthlyRevenue = 'canViewMonthlyRevenue';
  static const canUseAIMentor = 'canUseAIMentor';
  static const canUseCalendarAI = 'canUseCalendarAI';
  static const canAccessCalendar = 'canAccessCalendar';
  static const canManageEmployees = 'canManageEmployees';
  static const canManageShop = 'canManageShop';
  static const canAccessShop = 'canAccessShop';
  static const canViewBookingRequests = 'canViewBookingRequests';
  static const canEditProfile = 'canEditProfile';
  static const canEditContactNumber = 'canEditContactNumber';
  static const canEditProfilePhoto = 'canEditProfilePhoto';
  static const canAddService = 'canAddService';
  static const canDeleteService = 'canDeleteService';
  static const canEditPortfolio = 'canEditPortfolio';
  static const canDeletePortfolio = 'canDeletePortfolio';
}

/// 6 Admin Controls defined in Beautyleap Documentation
class AdminControls {
  static const aiMentor = 'aiMentor';
  static const calendarAI = 'calendarAI';
  static const staffManagement = 'staffManagement';
  static const promotion = 'promotion';
  static const canCreateInvoice = 'canCreateInvoice';
  static const canViewInvoice = 'canViewInvoice';
}

/// Access Guard Utility
class PermissionGuard {
  static bool check(UserModel? user, String permission, {String? adminControlKey}) {
    if (user == null) return false;
    return user.canAccess(permission, adminControl: adminControlKey);
  }

  static bool checkAdminControl(UserModel? user, String adminControlKey) {
    if (user == null) return false;
    return user.isAdminControlEnabled(adminControlKey);
  }

  static bool isOwner(UserModel? user) => user?.isOwner ?? false;
  static bool isManager(UserModel? user) => user?.isManager ?? false;
  static bool isStaff(UserModel? user) => user?.isStaff ?? false;
  static bool isAdmin(UserModel? user) => user?.isAdmin ?? false;

  // Specific Feature Access Helpers
  static bool canViewBookingsUser(UserModel? u) => u?.hasPermission(AppPermissions.canViewBookings) ?? false;
  static bool canAddClientUser(UserModel? u) => u?.hasPermission(AppPermissions.canAddClient) ?? false;
  static bool canEditClientUser(UserModel? u) => u?.hasPermission(AppPermissions.canEditClient) ?? false;
  static bool canDeleteClientUser(UserModel? u) => u?.hasPermission(AppPermissions.canDeleteClient) ?? false;
  static bool canPromoteClientUser(UserModel? u) => u?.canAccess(AppPermissions.canPromoteClient, adminControl: AdminControls.promotion) ?? false;
  static bool canBillClientUser(UserModel? u) => u?.hasPermission(AppPermissions.canBillClient) ?? false;
  static bool canCreateInvoiceUser(UserModel? u) => u?.canAccess(AppPermissions.canBillClient, adminControl: AdminControls.canCreateInvoice) ?? false;
  static bool canViewInvoiceUser(UserModel? u) => u?.canAccess(AppPermissions.canBillClient, adminControl: AdminControls.canViewInvoice) ?? false;
  static bool canManageReviewsUser(UserModel? u) => u?.hasPermission(AppPermissions.canManageReviews) ?? false;
  static bool canViewMonthlyRevenueUser(UserModel? u) => u?.hasPermission(AppPermissions.canViewMonthlyRevenue) ?? false;
  static bool canUseAIMentorUser(UserModel? u) => u?.canAccess(AppPermissions.canUseAIMentor, adminControl: AdminControls.aiMentor) ?? false;
  static bool canUseCalendarAIUser(UserModel? u) => u?.canAccess(AppPermissions.canUseCalendarAI, adminControl: AdminControls.calendarAI) ?? false;
  static bool canAccessCalendarUser(UserModel? u) => u?.hasPermission(AppPermissions.canAccessCalendar) ?? false;
  static bool canManageEmployeesUser(UserModel? u) => u?.canAccess(AppPermissions.canManageEmployees, adminControl: AdminControls.staffManagement) ?? false;
  static bool canManageShopUser(UserModel? u) => u?.hasPermission(AppPermissions.canManageShop) ?? false;
  static bool canAccessShopUser(UserModel? u) => u?.hasPermission(AppPermissions.canAccessShop) ?? false;
}
