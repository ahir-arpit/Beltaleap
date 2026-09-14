import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:salon_app/model/subscription_model.dart';
import 'package:salon_app/services/api_services.dart';

class SubscriptionController extends ChangeNotifier {
  late Razorpay _razorpay;

  List<SubscriptionPlan> _plans = [];
  CurrentSubscription? _currentSubscription;
  bool _isLoading = false;
  bool _isProcessing = false;
  String? _errorMessage;
  String? _successMessage;
  String? _pendingSubscriptionId;

  // Coupon state
  CouponValidationResponse? _couponResult;
  bool _isValidatingCoupon = false;

  SubscriptionController() {
    _initRazorpay();
  }

  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  // Getters
  List<SubscriptionPlan> get plans => _plans;
  CurrentSubscription? get currentSubscription => _currentSubscription;
  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  CouponValidationResponse? get couponResult => _couponResult;
  bool get isValidatingCoupon => _isValidatingCoupon;

  void clearMessages() {
    _successMessage = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchSubscriptionData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final plansResult = await ApiService.getSubscriptionPlans();
      _plans = plansResult;

      final currentResult = await ApiService.getCurrentSubscription();
      _currentSubscription = currentResult;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> purchasePlan(
    String planId, {
    required double price,
    required String planName,
    String? couponCode,
    String? keyId,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final responseData = await ApiService.createSubscriptionOrder(
        planId: planId,
        couponCode: couponCode,
      );

      final Map<String, dynamic> orderMap =
          (responseData['order'] is Map<String, dynamic>)
              ? responseData['order']
              : responseData;

      final subMap = responseData['subscription'] is Map
          ? responseData['subscription']
          : null;
      _pendingSubscriptionId = (subMap?['_id'] ??
              subMap?['id'] ??
              responseData['subscriptionId'] ??
              '')
          .toString();

      final orderId = (orderMap['id'] ??
              orderMap['order_id'] ??
              responseData['razorpayOrderId'] ??
              responseData['orderId'] ??
              responseData['_id'] ??
              '')
          .toString();

      final razorKey = (orderMap['key_id'] ??
              responseData['key_id'] ??
              responseData['razorpayKeyId'] ??
              keyId ??
              'rzp_test_SndJXuZ7KnhFDy')
          .toString();

      final rawAmount = orderMap['amount'] ?? responseData['amount'];
      final currency =
          (orderMap['currency'] ?? responseData['currency'] ?? 'INR').toString();

      int amountInPaise;
      if (rawAmount is num) {
        amountInPaise =
            rawAmount >= 10000 ? rawAmount.toInt() : (rawAmount * 100).toInt();
      } else if (rawAmount != null) {
        final parsed = num.tryParse(rawAmount.toString()) ?? (price * 100);
        amountInPaise =
            parsed >= 10000 ? parsed.toInt() : (parsed * 100).toInt();
      } else {
        amountInPaise = (price * 100).toInt();
      }

      print('========== OPEN RAZORPAY ==========');
      print('KEY => $razorKey');
      print('ORDER ID => $orderId');
      print('AMOUNT IN PAISE => $amountInPaise');
      print('===================================');

      _openRazorpayCheckout(
        orderId: orderId,
        amountInPaise: amountInPaise,
        currency: currency,
        planName: planName,
        razorKey: razorKey,
      );

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false;
      notifyListeners();
      return false;
    }
  }

  void _openRazorpayCheckout({
    required String orderId,
    required int amountInPaise,
    required String currency,
    required String planName,
    required String razorKey,
  }) {
    final options = {
      'key': razorKey,
      'amount': amountInPaise,
      'currency': currency,
      'name': 'BeltaLeap',
      'description': '$planName Subscription',
      if (orderId.isNotEmpty) 'order_id': orderId,
      'prefill': {
        'contact': '',
        'email': '',
      },
      'theme': {
        'color': '#8B2BE2',
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      _errorMessage = 'Razorpay checkout error: $e';
      _isProcessing = false;
      notifyListeners();
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    print('PAYMENT SUCCESS');
    print('PAYMENT ID => ${response.paymentId}');
    print('ORDER ID => ${response.orderId}');
    print('SIGNATURE => ${response.signature}');

    try {
      final updatedSub = await ApiService.verifySubscriptionPayment(
        paymentId: response.paymentId ?? '',
        orderId: response.orderId ?? '',
        signature: response.signature ?? '',
        subscriptionId: _pendingSubscriptionId,
      );

      _currentSubscription = updatedSub;
      _successMessage = 'Subscription Activated Successfully 🎉';
    } catch (e) {
      _errorMessage = 'Payment verification failed: $e';
    } finally {
      _isProcessing = false;
      notifyListeners();
      await fetchSubscriptionData();
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('PAYMENT ERROR code: ${response.code} | message: ${response.message}');
    _errorMessage = 'Payment Failed (${response.code}): ${response.message}';
    _isProcessing = false;
    notifyListeners();
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('EXTERNAL WALLET: ${response.walletName}');
    _isProcessing = false;
    notifyListeners();
  }

  Future<void> validateCoupon(String code, {String? planId}) async {
    if (code.trim().isEmpty) return;
    _isValidatingCoupon = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      _couponResult = await ApiService.validateCoupon(code: code.trim(), planId: planId);
      if (_couponResult?.valid == true) {
        _successMessage =
            'Coupon applied! Discounted price: ₹${_couponResult?.discountedPrice?.toStringAsFixed(0)}';
      } else {
        _errorMessage = _couponResult?.message ?? 'Invalid coupon code';
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isValidatingCoupon = false;
      notifyListeners();
    }
  }

  Future<bool> activateFreeTrial(String couponCode) async {
    if (couponCode.trim().isEmpty) {
      _errorMessage = 'Please enter a valid coupon code for Free Trial';
      notifyListeners();
      return false;
    }
    _isProcessing = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updatedSub = await ApiService.activateFreeTrial(couponCode: couponCode.trim());
      _currentSubscription = updatedSub;
      _successMessage = 'Free Trial activated successfully 🎉';
      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> redeemExtraDays(String couponCode) async {
    if (couponCode.trim().isEmpty) {
      _errorMessage = 'Please enter a valid coupon code for Extra Days';
      notifyListeners();
      return false;
    }
    _isProcessing = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updatedSub = await ApiService.redeemExtraDays(couponCode: couponCode.trim());
      _currentSubscription = updatedSub;
      _successMessage = 'Extra days redeemed successfully 🎁';
      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false;
      notifyListeners();
      return false;
    }
  }
}
