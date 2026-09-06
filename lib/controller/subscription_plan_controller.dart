import 'package:flutter/material.dart';
import '../model/subscription_plan_model.dart';
import '../services/subscription_plan_service.dart';

class SubscriptionPlanController extends ChangeNotifier {
  final SubscriptionPlanService _service = SubscriptionPlanService();

  List<SubscriptionPlan> _plans = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SubscriptionPlan> get plans => _plans;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPlans() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _service.getPlans();
      if (res.isNotEmpty) {
        _plans = res;
      } else {
        _plans = _getDefaultSamplePlans();
      }
    } catch (e) {
      _errorMessage = 'Failed to load plans: $e';
      _plans = _getDefaultSamplePlans();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPlan({
    required String name,
    required int duration,
    required double mrp,
    required double discountPrice,
    required String features,
    required String description,
    required bool isActive,
    required int bonusDays,
    required int bonusMonths,
  }) async {
    final created = await _service.createPlan(
      name: name,
      duration: duration,
      mrp: mrp,
      discountPrice: discountPrice,
      features: features,
      description: description,
      isActive: isActive,
      bonusDays: bonusDays,
      bonusMonths: bonusMonths,
    );

    await fetchPlans();
    return created != null;
  }

  Future<bool> updatePlan({
    required String planId,
    required String name,
    required int duration,
    required double mrp,
    required double discountPrice,
    required String features,
    required String description,
    required bool isActive,
    required int bonusDays,
    required int bonusMonths,
  }) async {
    final updated = await _service.updatePlan(
      planId: planId,
      name: name,
      duration: duration,
      mrp: mrp,
      discountPrice: discountPrice,
      features: features,
      description: description,
      isActive: isActive,
      bonusDays: bonusDays,
      bonusMonths: bonusMonths,
    );

    await fetchPlans();
    return updated != null;
  }

  Future<bool> deletePlan(String planId) async {
    final ok = await _service.deletePlan(planId);
    await fetchPlans();
    return ok;
  }

  Future<bool> seedPlans() async {
    final ok = await _service.seedPlans();
    await fetchPlans();
    return ok;
  }

  List<SubscriptionPlan> _getDefaultSamplePlans() {
    return [
      SubscriptionPlan(
        id: 'plan1',
        name: 'Plan 1 (1-Year)',
        duration: 1,
        mrp: 14999,
        discountPrice: 9500,
        features: 'Single Salon, Multiple User Access',
        description: '1 Year Subscription Plan',
        isActive: true,
        bonusDays: 0,
        bonusMonths: 0,
      ),
      SubscriptionPlan(
        id: 'plan2',
        name: 'Growth plan',
        duration: 1,
        mrp: 35000,
        discountPrice: 33000,
        features: '1 year vip access, 30 primium leads, 3 month social media in peak season, 2 Ai reel, 15 posters for promotion.\nNo guarantees',
        description: 'Growth Subscription Plan',
        isActive: true,
        bonusDays: 7,
        bonusMonths: 1,
      ),
      SubscriptionPlan(
        id: 'plan3',
        name: 'Plan 2 (2-Year)',
        duration: 2,
        mrp: 29999,
        discountPrice: 14999,
        features: 'Single Salon, Multiple User Access',
        description: '2 Year Subscription Plan',
        isActive: true,
        bonusDays: 0,
        bonusMonths: 0,
      ),
      SubscriptionPlan(
        id: 'plan4',
        name: 'Plan 3 (Mega Fest 3-Year Offer)',
        duration: 3,
        mrp: 44999,
        discountPrice: 17999,
        features: 'Single Salon, Multiple User Access',
        description: '3 Year Mega Fest Offer',
        isActive: true,
        bonusDays: 0,
        bonusMonths: 0,
      ),
    ];
  }
}
