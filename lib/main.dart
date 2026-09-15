import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:salon_app/controller/language_controller.dart';
import 'package:salon_app/controller/add_servicecontroller.dart';
import 'package:salon_app/controller/all_invoicecontroller.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/booking_controller.dart';
import 'package:salon_app/controller/business_controller.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/controller/cart_controller.dart';
import 'package:salon_app/controller/client_controller.dart';
import 'package:salon_app/controller/client_infocontroller.dart';
import 'package:salon_app/controller/dashboard_controller.dart';
import 'package:salon_app/controller/invoice_controller.dart';
import 'package:salon_app/controller/password_controller.dart';
import 'package:salon_app/controller/profile_controller.dart';
import 'package:salon_app/controller/profile_edits_controller.dart';
import 'package:salon_app/controller/revenue_controller.dart';
import 'package:salon_app/controller/review_controller.dart';
import 'package:salon_app/controller/service_controller.dart';
import 'package:salon_app/controller/staff_controller.dart';
import 'package:salon_app/controller/working_controller.dart';
import 'package:salon_app/controller/admin_dashboard_controller.dart';
import 'package:salon_app/controller/admin_users_controller.dart';
import 'package:salon_app/controller/admin_salons_controller.dart';
import 'package:salon_app/controller/admin_agent_staff_controller.dart';
import 'package:salon_app/controller/support_controller.dart';
import 'package:salon_app/controller/payment_collection_controller.dart';
import 'package:salon_app/controller/subscription_payment_controller.dart';
import 'package:salon_app/controller/token_usage_controller.dart';
import 'package:salon_app/controller/announcement_controller.dart';
import 'package:salon_app/controller/coupon_controller.dart';
import 'package:salon_app/controller/subscription_audit_controller.dart';
import 'package:salon_app/controller/company_agent_dashboard_controller.dart';
import 'package:salon_app/controller/salesperson_dashboard_controller.dart';
import 'package:salon_app/controller/support_team_controller.dart';
import 'package:salon_app/view/admin_dashboard_screen.dart';
import 'package:salon_app/view/company_agent_dashboard_screen.dart';
import 'package:salon_app/view/salesperson_dashboard_screen.dart';
import 'package:salon_app/view/support_team_dashboard_screen.dart';
import 'package:salon_app/view/home_view.dart';
import 'package:salon_app/view/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // AUTH CONTROLLER
  final authController = AuthController();

  // CHECK LOGIN SESSION
  await authController.checkSession();

  runApp(BeltaLeapApp(authController: authController));
}

class BeltaLeapApp extends StatelessWidget {
  final AuthController authController;

  const BeltaLeapApp({super.key, required this.authController});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authController),

        ChangeNotifierProvider(
          create: (_) {
            final lc = LanguageController();
            lc.loadSavedLanguage();
            if (authController.isLoggedIn && authController.user != null) {
              lc.syncFromUser(authController.user!.language);
            }
            return lc;
          },
        ),

        ChangeNotifierProvider(create: (_) => ShopController()),

        ChangeNotifierProvider(create: (_) => AdminDashboardController()),

        ChangeNotifierProvider(create: (_) => AdminUsersController()),

        ChangeNotifierProvider(create: (_) => AdminSalonsController()),

        ChangeNotifierProvider(create: (_) => AdminAgentStaffController()),

        ChangeNotifierProvider(create: (_) => DashboardController()),

        ChangeNotifierProvider(create: (_) => ClientController()),

        ChangeNotifierProvider(create: (_) => AddServicecontroller()),

        ChangeNotifierProvider(create: (_) => BookingController()),

        ChangeNotifierProvider(create: (_) => ClientInfoController()),

        ChangeNotifierProvider(create: (_) => InvoiceController()),

        ChangeNotifierProvider(create: (_) => UpdatePasswordController()),

        ChangeNotifierProvider(create: (_) => ProfileController()),

        ChangeNotifierProvider(create: (_) => BusinessController()),

        ChangeNotifierProvider(create: (_) => WorkingHoursController()),

        ChangeNotifierProvider(create: (_) => UserProfileController()),

        ChangeNotifierProvider(create: (_) => BillInvoicesController()),

        ChangeNotifierProvider(create: (_) => ServicesProductsController()),

        ChangeNotifierProvider(create: (_) => RevenueController()),

        ChangeNotifierProvider(create: (_) => StaffController()),

        ChangeNotifierProvider(create: (_) => ReviewController()),

        ChangeNotifierProvider(create: (_) => SupportController()),

        ChangeNotifierProvider(create: (_) => PaymentCollectionController()),

        ChangeNotifierProvider(create: (_) => SubscriptionPaymentController()),

        ChangeNotifierProvider(create: (_) => TokenUsageController()),

        ChangeNotifierProvider(create: (_) => AnnouncementController()),

        ChangeNotifierProvider(create: (_) => CouponController()),

        ChangeNotifierProvider(create: (_) => SubscriptionAuditController()),

        ChangeNotifierProvider(create: (_) => CompanyAgentDashboardController()),

        ChangeNotifierProvider(create: (_) => SalespersonDashboardController()),

        ChangeNotifierProvider(create: (_) => SupportTeamController()),

        ChangeNotifierProvider(create: (_) => CartController()..fetchCart()),
      ],

      child: MaterialApp(
        title: 'Salon App',

        debugShowCheckedModeBanner: false,

        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8947C5)),
        ),

        // CHECK LOGIN
        home: authController.isLoggedIn
            ? (authController.isAdmin
                ? const AdminDashboardScreen()
                : (authController.isSupportTeam
                    ? const SupportTeamDashboardScreen()
                    : (authController.isSalesperson
                        ? const SalespersonDashboardScreen()
                        : (authController.isCompanyAgent
                            ? const CompanyAgentDashboardScreen()
                            : const HomeView()))))
            : const LoginScreen(),
      ),
    );
  }
}
