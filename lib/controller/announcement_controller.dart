import 'package:flutter/material.dart';
import '../model/announcement_model.dart';
import '../services/announcement_service.dart';

class AnnouncementController extends ChangeNotifier {
  final AnnouncementService _service;

  AnnouncementController({AnnouncementService? service})
      : _service = service ?? AnnouncementService();

  List<Announcement> _announcements = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Getters
  List<Announcement> get announcements => _announcements;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAnnouncements({String? token}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final list = await _service.fetchAdminAnnouncements(token: token);
      _announcements = list;
    } catch (e) {
      debugPrint('Error fetching announcements: $e');
      _errorMessage = 'Failed to load announcements';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAnnouncement({
    required String title,
    required String description,
    String? imagePath,
    required String priority,
    required bool isActive,
    required String date,
    required String time,
    required String buttonText,
    required String buttonLink,
    String? token,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.createAnnouncement(
        title: title,
        description: description,
        imagePath: imagePath,
        priority: priority,
        isActive: isActive,
        date: date,
        time: time,
        buttonText: buttonText,
        buttonLink: buttonLink,
        token: token,
      );

      // Create new Announcement object and add to local list immediately
      final newAnnouncement = Announcement(
        id: result['announcement']?['_id']?.toString() ?? 'announce_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description,
        image: imagePath ?? 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&auto=format&fit=crop',
        priority: priority,
        isActive: isActive,
        date: date,
        time: time,
        actionButton: AnnouncementActionButton(text: buttonText, link: buttonLink),
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      _announcements.insert(0, newAnnouncement);
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error creating announcement: $e');
      _errorMessage = 'Failed to create announcement';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAnnouncement({
    required String id,
    required String title,
    required String description,
    String? imagePath,
    required String priority,
    required bool isActive,
    required String date,
    required String time,
    required String buttonText,
    required String buttonLink,
    String? token,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.updateAnnouncement(
        id: id,
        title: title,
        description: description,
        imagePath: imagePath,
        priority: priority,
        isActive: isActive,
        date: date,
        time: time,
        buttonText: buttonText,
        buttonLink: buttonLink,
        token: token,
      );

      final index = _announcements.indexWhere((a) => a.id == id);
      if (index != -1) {
        final existing = _announcements[index];
        _announcements[index] = existing.copyWith(
          title: title,
          description: description,
          image: (imagePath != null && imagePath.isNotEmpty && !imagePath.startsWith('http')) ? imagePath : existing.image,
          priority: priority,
          isActive: isActive,
          date: date,
          time: time,
          actionButton: AnnouncementActionButton(text: buttonText, link: buttonLink),
          updatedAt: DateTime.now().toIso8601String(),
        );
      }
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating announcement: $e');
      _errorMessage = 'Failed to update announcement';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAnnouncement(String id, {String? token}) async {
    try {
      await _service.deleteAnnouncement(id: id, token: token);
      _announcements.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting announcement: $e');
      return false;
    }
  }

  Future<void> toggleActiveStatus(Announcement announcement, {String? token}) async {
    final updatedStatus = !announcement.isActive;
    await updateAnnouncement(
      id: announcement.id,
      title: announcement.title,
      description: announcement.description,
      priority: announcement.priority,
      isActive: updatedStatus,
      date: announcement.date,
      time: announcement.time,
      buttonText: announcement.actionButton.text,
      buttonLink: announcement.actionButton.link,
      token: token,
    );
  }
}
