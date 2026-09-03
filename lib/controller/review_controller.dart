import 'package:flutter/foundation.dart';
import 'package:salon_app/model/review_model.dart';
import 'package:salon_app/services/api_services.dart';

class ReviewController extends ChangeNotifier {
  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _error;

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get error => _error;

  ReviewStats get stats => ReviewStats.fromReviews(_reviews);

  Future<void> fetchReviews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final List<dynamic> data = await ApiService.fetchReviews();
      _reviews = data.map((e) => ReviewModel.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateReview({
    required String reviewId,
    int? rating,
    String? comment,
  }) async {
    try {
      final updatedJson = await ApiService.updateReview(
        reviewId: reviewId,
        rating: rating,
        comment: comment,
      );
      final updatedReview = ReviewModel.fromJson(updatedJson);
      final index = _reviews.indexWhere((r) => r.id == reviewId);
      if (index != -1) {
        _reviews[index] = updatedReview;
      } else {
        await fetchReviews();
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteReview(String reviewId) async {
    try {
      await ApiService.deleteReview(reviewId);
      _reviews.removeWhere((r) => r.id == reviewId);
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refresh() async => fetchReviews();
}
