class ReviewModel {
  final String id;
  final String business;
  final String customerName;
  final int rating; // 1-5
  final String comment;
  final String serviceType;
  final bool isApproved;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.business,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.serviceType,
    required this.isApproved,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    int parsedRating = 0;
    if (json['rating'] is num) {
      parsedRating = (json['rating'] as num).toInt();
    } else if (json['rating'] != null) {
      parsedRating = int.tryParse(json['rating'].toString()) ?? 0;
    }

    return ReviewModel(
      id: json['_id'] ?? json['id'] ?? '',
      business: json['business'] is Map
          ? (json['business']['_id'] ?? '')
          : (json['business'] ?? ''),
      customerName: json['customerName'] ?? 'Anonymous Client',
      rating: parsedRating.clamp(1, 5),
      comment: json['comment'] ?? '',
      serviceType: json['serviceType'] ?? '',
      isApproved: json['isApproved'] ?? true,
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
    };
  }

  String get displayDate {
    final local = createdAt.toLocal();
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }
}

class ReviewStats {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution; // {5: count, 4: count, 3: count, 2: count, 1: count}

  ReviewStats({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  factory ReviewStats.fromReviews(List<ReviewModel> reviews) {
    if (reviews.isEmpty) {
      return ReviewStats(
        averageRating: 0.0,
        totalReviews: 0,
        ratingDistribution: {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
      );
    }

    final distribution = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    int sum = 0;

    for (final review in reviews) {
      sum += review.rating;
      if (distribution.containsKey(review.rating)) {
        distribution[review.rating] = distribution[review.rating]! + 1;
      }
    }

    return ReviewStats(
      averageRating: sum / reviews.length,
      totalReviews: reviews.length,
      ratingDistribution: distribution,
    );
  }
}
