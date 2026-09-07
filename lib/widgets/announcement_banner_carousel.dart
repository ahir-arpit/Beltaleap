import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/announcement_controller.dart';
import '../model/announcement_model.dart';
import '../utils/api_constants.dart';
import '../view/announcement_detail_screen.dart';

class AnnouncementBannerCarousel extends StatefulWidget {
  const AnnouncementBannerCarousel({super.key});

  @override
  State<AnnouncementBannerCarousel> createState() =>
      _AnnouncementBannerCarouselState();
}

class _AnnouncementBannerCarouselState
    extends State<AnnouncementBannerCarousel> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<AnnouncementController>();
      if (ctrl.announcements.isEmpty && !ctrl.isLoading) {
        ctrl.fetchAnnouncements();
      }
    });

    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      final ctrl = context.read<AnnouncementController>();
      final list = ctrl.announcements.where((a) => a.isActive).toList();
      final total = list.isNotEmpty ? list.length : 1;
      if (total > 1 && _pageController.hasClients) {
        final nextPage = (_currentIndex + 1) % total;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // Fallback demo item matching screenshot exactly
  Announcement get _fallbackAnnouncement {
    return Announcement(
      id: 'demo-1',
      title: 'Raksha bandhan special discount',
      description: 'This is our demo',
      image: '',
      priority: 'high',
      isActive: true,
      date: '28 to 01',
      time: '',
      actionButton: AnnouncementActionButton(
        text: 'Click for avail this',
        link: '',
      ),
      createdAt: '',
      updatedAt: '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AnnouncementController>(
      builder: (context, controller, child) {
        final activeList =
            controller.announcements.where((a) => a.isActive).toList();

        final items =
            activeList.isNotEmpty ? activeList : [_fallbackAnnouncement];
        final itemCount = items.length;

        return Container(
          width: double.infinity,
          height: 185,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: itemCount,
                  onPageChanged: (idx) {
                    setState(() => _currentIndex = idx);
                  },
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _buildBannerCard(context, item);
                  },
                ),

                // Bottom Right Carousel Dots Indicator
                if (itemCount > 1)
                  Positioned(
                    right: 20,
                    bottom: 16,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(itemCount, (idx) {
                        final isSelected = idx == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(left: 4),
                          width: isSelected ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF7E22CE)
                                : const Color(0xFFE9D5FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        );
                      }),
                    ),
                  )
                else
                  Positioned(
                    right: 20,
                    bottom: 16,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 18,
                          height: 6,
                          decoration: BoxDecoration(
                            color: const Color(0xFF7E22CE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9D5FF),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9D5FF),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBannerCard(BuildContext context, Announcement announcement) {
    final bool hasImage = announcement.image.isNotEmpty;
    final String imageUrl = ApiConstants.imageUrl(announcement.image);

    return InkWell(
      onTap: () {
        if (announcement.id != 'demo-1') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  AnnouncementDetailScreen(announcement: announcement),
            ),
          );
        }
      },
      child: Row(
        children: [
          // Left Content Section
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Megaphone Pill Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E8FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.campaign_rounded,
                              size: 14,
                              color: Color(0xFF9333EA),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              announcement.badge.isNotEmpty
                                  ? announcement.badge.toUpperCase()
                                  : 'ANNOUNCEMENT',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF9333EA),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Title
                      Text(
                        announcement.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Subtitle / Description
                      if (announcement.description.isNotEmpty)
                        Text(
                          announcement.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      const SizedBox(height: 8),

                      // Date Pill
                      if (announcement.date.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFFE2E8F0), width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 12,
                                color: Color(0xFF9333EA),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                announcement.date,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF475569),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  // Action Button
                  ElevatedButton(
                    onPressed: () {
                      if (announcement.id != 'demo-1') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AnnouncementDetailScreen(
                                announcement: announcement),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7E22CE),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          announcement.actionButton.text.isNotEmpty
                              ? announcement.actionButton.text
                              : 'Click for avail this',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Soft Color / Image Section
          Expanded(
            flex: 2,
            child: Container(
              height: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF3E8FF),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: hasImage
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.campaign_outlined,
                          size: 40,
                          color: Color(0xFFC084FC),
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.campaign_outlined,
                        size: 44,
                        color: Color(0xFFC084FC),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
