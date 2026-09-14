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
      _plans = res;
    } catch (e) {
      _errorMessage = 'Failed to load plans: $e';
      _plans = [];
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
}
