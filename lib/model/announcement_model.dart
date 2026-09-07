class AnnouncementActionButton {
  final String text;
  final String link;

  AnnouncementActionButton({
    required this.text,
    required this.link,
  });

  factory AnnouncementActionButton.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return AnnouncementActionButton(
        text: json['text']?.toString() ?? '',
        link: json['link']?.toString() ?? '',
      );
    }
    return AnnouncementActionButton(text: '', link: '');
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'link': link,
    };
  }
}

class Announcement {
  final String id;
  final String title;
  final String description;
  final String image;
  final String priority;
  final bool isActive;
  final String date;
  final String time;
  final String badge;
  final AnnouncementActionButton actionButton;
  final String createdAt;
  final String updatedAt;

  Announcement({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.priority,
    required this.isActive,
    required this.date,
    required this.time,
    this.badge = 'ANNOUNCEMENT',
    required this.actionButton,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    final actionBtnData = json['actionButton'] ?? json['action_button'];
    final btnObj = AnnouncementActionButton.fromJson(actionBtnData);

    // Support flat actionButtonText / actionButtonLink / buttonText returned by backend
    final btnText = btnObj.text.isNotEmpty
        ? btnObj.text
        : (json['actionButtonText']?.toString() ?? json['buttonText']?.toString() ?? '');
    final btnLink = btnObj.link.isNotEmpty
        ? btnObj.link
        : (json['actionButtonLink']?.toString() ?? json['buttonLink']?.toString() ?? '');

    // Parse image or imageUrl from backend
    final rawImage = json['imageUrl']?.toString() ?? json['image']?.toString() ?? '';

    // Convert numeric or string priority from backend
    final rawPriority = json['priority']?.toString() ?? 'medium';
    String normalizedPriority;
    if (rawPriority == '1' || rawPriority.toLowerCase() == 'high') {
      normalizedPriority = 'high';
    } else if (rawPriority == '3' || rawPriority.toLowerCase() == 'low') {
      normalizedPriority = 'low';
    } else {
      normalizedPriority = 'medium';
    }

    String formattedDate = json['date']?.toString() ?? '';
    if (formattedDate.isEmpty && json['validFrom'] != null) {
      try {
        final dt = DateTime.parse(json['validFrom'].toString());
        const months = [
          'January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December'
        ];
        formattedDate = '${dt.day} ${months[dt.month - 1]} ${dt.year}';
      } catch (_) {}
    }

    final status = json['status']?.toString() ?? '';
    final bool isItemActive = status.isNotEmpty
        ? status == 'active'
        : (json['isActive'] == true || json['isActive'] == 'true' || json['active'] == true);

    return Announcement(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: rawImage,
      priority: normalizedPriority,
      isActive: isItemActive,
      date: formattedDate,
      time: json['time']?.toString() ?? '',
      badge: json['badge']?.toString() ?? 'ANNOUNCEMENT',
      actionButton: AnnouncementActionButton(text: btnText, link: btnLink),
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'image': image,
      'priority': priority,
      'isActive': isActive,
      'date': date,
      'time': time,
      'actionButton': actionButton.toJson(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Announcement copyWith({
    String? id,
    String? title,
    String? description,
    String? image,
    String? priority,
    bool? isActive,
    String? date,
    String? time,
    AnnouncementActionButton? actionButton,
    String? createdAt,
    String? updatedAt,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      priority: priority ?? this.priority,
      isActive: isActive ?? this.isActive,
      date: date ?? this.date,
      time: time ?? this.time,
      actionButton: actionButton ?? this.actionButton,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
