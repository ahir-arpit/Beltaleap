import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/review_controller.dart';
import 'package:salon_app/model/review_model.dart';
import 'package:salon_app/utils/app_colours.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/view/calender_view.dart';
import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/home_view.dart';
import 'package:salon_app/view/review_screen.dart';
import 'package:salon_app/view/setting_scrreen.dart';
import 'package:salon_app/view/shop_screen.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/business_controller.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/widgets/bottom_navigation.dart';

class ReviewListScreen extends StatefulWidget {
  final int initialSelectedIndex;
  const ReviewListScreen({super.key, this.initialSelectedIndex = 5});

  @override
  State<ReviewListScreen> createState() => _ReviewListScreenState();
}

class _ReviewListScreenState extends State<ReviewListScreen> {
  late int _selectedTab;
  int _filterStar = 0; // 0 = All, 1-5 = Filter by specific star rating

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSelectedIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewController>().fetchReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedTab,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeView()),
              );
              break;
            case 1:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canUseCalendarAI,
                  adminControl: AdminControls.calendarAI,
                  deniedMessage: 'You do not have permission to access Calendar AI',
                  disabledMessage: 'Calendar AI features have been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CalendarView()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ClientsView()),
              );
              break;
            case 3:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canUseAIMentor,
                  adminControl: AdminControls.aiMentor,
                  deniedMessage: 'You do not have permission to use AI Mentor',
                  disabledMessage: 'AI Mentor has been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => const AiMentorScreen(initialSelectedIndex: 3)),
              );
              break;
            case 4:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canAccessShop,
                  deniedMessage: 'You do not have permission to access the shop',
                  disabledMessage: 'Shop access has been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => ShopController(),
                    child: const ShopScreen(),
                  ),
                ),
              );
              break;
            case 5:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              break;
          }
        },
      ),
      body: Consumer<ReviewController>(
        builder: (context, reviewCtrl, _) {
          final stats = reviewCtrl.stats;
          var reviewsList = reviewCtrl.reviews;

          if (_filterStar > 0) {
            reviewsList = reviewsList.where((r) => r.rating == _filterStar).toList();
          }

          return RefreshIndicator(
            onRefresh: reviewCtrl.refresh,
            color: AppColors.purple500,
            child: CustomScrollView(
              slivers: [
                // Top Header with Gradient Summary (Matching Clients & Bookings Screen!)
                SliverToBoxAdapter(
                  child: _buildHeader(stats, reviewCtrl),
                ),

                // Star Filter Chips Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [0, 5, 4, 3, 2, 1].map((star) {
                          final isSelected = _filterStar == star;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _filterStar = star),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.purple500
                                      : Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.purple500
                                        : Colors.white.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      star == 0 ? 'All Reviews' : '$star ★',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                // Content Area
                if (reviewCtrl.isLoading)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  )
                else if (reviewCtrl.error != null)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.white70, size: 40),
                          const SizedBox(height: 8),
                          Text(
                            reviewCtrl.error!,
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: reviewCtrl.refresh,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.purple500,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (reviewsList.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.rate_review_outlined,
                              size: 48, color: Colors.white.withOpacity(0.5)),
                          const SizedBox(height: 12),
                          const Text(
                            'No reviews found',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Customer ratings and feedback will appear here.',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.7), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildReviewCard(reviewsList[i], reviewCtrl),
                        ),
                        childCount: reviewsList.length,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── HEADER WITH GRADIENT SUMMARY (Matching Total Clients & Bookings) ──
  Widget _buildHeader(ReviewStats stats, ReviewController reviewCtrl) {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Row: Back Button + Title + Share QR Button
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  Text(
                    'Ratings & Reviews',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () async {
                      final user = context.read<AuthController>().user;
                      final bCtrl = context.read<BusinessController>();
                      if (bCtrl.businessModel == null) {
                        await bCtrl.getBusinessProfile();
                      }
                      final business = bCtrl.businessModel;

                      final String bId = (user?.effectiveBusinessId != null &&
                              user!.effectiveBusinessId.isNotEmpty)
                          ? user.effectiveBusinessId
                          : ((business?.id != null && business!.id!.isNotEmpty)
                              ? business.id!
                              : '');

                      final String bName = (business?.businessName != null &&
                              business!.businessName!.isNotEmpty)
                          ? business.businessName!
                          : (user?.salonName.isNotEmpty == true
                              ? user!.salonName
                              : 'Our Salon');

                      if (!context.mounted) return;
                      if (bId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Unable to load business details. Please try again.'),
                          ),
                        );
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReviewQRScreen(
                            businessId: bId,
                            businessName: bName,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.qr_code, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text('Share QR',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Average Rating & Star Distribution Summary Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: Row(
                  children: [
                    // Left Column: Big Average Rating & Stars
                    Column(
                      children: [
                        Text(
                          stats.averageRating.toStringAsFixed(1),
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < stats.averageRating.round()
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.amber,
                              size: 14,
                            );
                          }),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${stats.totalReviews} ${stats.totalReviews == 1 ? "review" : "reviews"}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 14),
                    Container(height: 80, width: 1, color: Colors.white24),
                    const SizedBox(width: 14),

                    // Right Column: 5★ to 1★ Progress Bars
                    Expanded(
                      child: Column(
                        children: [5, 4, 3, 2, 1].map((star) {
                          final count = stats.ratingDistribution[star] ?? 0;
                          final pct = stats.totalReviews == 0
                              ? 0.0
                              : count / stats.totalReviews;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Text('$star',
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 10)),
                                const SizedBox(width: 2),
                                const Icon(Icons.star,
                                    color: Colors.amber, size: 10),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: pct,
                                      backgroundColor: Colors.white24,
                                      valueColor:
                                          const AlwaysStoppedAnimation(Colors.amber),
                                      minHeight: 5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                SizedBox(
                                  width: 16,
                                  child: Text(
                                    '$count',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 10),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── REVIEW CARD (Matching Client & Booking Card Aesthetics) ──
  Widget _buildReviewCard(ReviewModel review, ReviewController reviewCtrl) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF7E22CE).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.purple500.withOpacity(0.4),
                    child: Text(
                      review.customerName.isNotEmpty
                          ? review.customerName[0].toUpperCase()
                          : 'A',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.customerName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (review.serviceType.isNotEmpty)
                        Text(
                          review.serviceType,
                          style: TextStyle(
                              fontSize: 10, color: Colors.white.withOpacity(0.7)),
                        ),
                    ],
                  ),
                ],
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < review.rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 14,
                  );
                }),
              ),
            ],
          ),

          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '"${review.comment}"',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],

          const SizedBox(height: 8),
          Divider(color: Colors.white.withOpacity(0.12), height: 1),
          const SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                review.displayDate,
                style:
                    TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.6)),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      final user = context.read<AuthController>().user;
                      if (user != null) {
                        final allowed = checkPermission(
                          context: context,
                          user: user,
                          permission: AppPermissions.canManageReviews,
                          deniedMessage: 'You do not have permission to manage reviews',
                          disabledMessage: 'Review management has been disabled',
                        );
                        if (!allowed) return;
                      }
                      _showUpdateReviewDialog(review, reviewCtrl);
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 12, color: Colors.white),
                        SizedBox(width: 3),
                        Text('Edit',
                            style: TextStyle(color: Colors.white, fontSize: 11)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  GestureDetector(
                    onTap: () {
                      final user = context.read<AuthController>().user;
                      if (user != null) {
                        final allowed = checkPermission(
                          context: context,
                          user: user,
                          permission: AppPermissions.canManageReviews,
                          deniedMessage: 'You do not have permission to manage reviews',
                          disabledMessage: 'Review management has been disabled',
                        );
                        if (!allowed) return;
                      }
                      _confirmDeleteReview(review, reviewCtrl);
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.delete_outline, size: 12, color: Colors.white),
                        SizedBox(width: 3),
                        Text('Delete',
                            style: TextStyle(color: Colors.white, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showUpdateReviewDialog(ReviewModel review, ReviewController reviewCtrl) {
    int selectedRating = review.rating;
    final commentController = TextEditingController(text: review.comment);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              title: const Text('Update Review',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rating (1 to 5 Stars):',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starVal = index + 1;
                      return IconButton(
                        icon: Icon(
                          starVal <= selectedRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 28,
                        ),
                        onPressed: () {
                          setDialogState(() => selectedRating = starVal);
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  const Text('Comment:',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Write updated feedback...',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.all(10),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child:
                      const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await reviewCtrl.updateReview(
                      reviewId: review.id,
                      rating: selectedRating,
                      comment: commentController.text.trim(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purple500,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Save Changes',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteReview(ReviewModel review, ReviewController reviewCtrl) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Review',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure you want to delete the review from ${review.customerName}?\nThis action cannot be undone.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await reviewCtrl.deleteReview(review.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
