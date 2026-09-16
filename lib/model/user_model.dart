class AdminControlsData {
  final bool aiMentor;
  final bool calendarAI;
  final bool staffManagement;
  final bool promotion;
  final bool canCreateInvoice;
  final bool canViewInvoice;

  const AdminControlsData({
    this.aiMentor = true,
    this.calendarAI = true,
    this.staffManagement = true,
    this.promotion = true,
    this.canCreateInvoice = true,
    this.canViewInvoice = true,
  });

  factory AdminControlsData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AdminControlsData();
    return AdminControlsData(
      aiMentor: json['aiMentor'] as bool? ?? true,
      calendarAI: json['calendarAI'] as bool? ?? true,
      staffManagement: json['staffManagement'] as bool? ?? true,
      promotion: json['promotion'] as bool? ?? true,
      canCreateInvoice: json['canCreateInvoice'] as bool? ?? true,
      canViewInvoice: json['canViewInvoice'] as bool? ?? true,
    );
  }

  bool hasAdminControl(String key) {
    switch (key) {
      case 'aiMentor':
        return aiMentor;
      case 'calendarAI':
        return calendarAI;
      case 'staffManagement':
        return staffManagement;
      case 'promotion':
        return promotion;
      case 'canCreateInvoice':
        return canCreateInvoice;
      case 'canViewInvoice':
        return canViewInvoice;
      default:
        return true;
    }
  }

  bool operator [](String key) => hasAdminControl(key);

  Map<String, dynamic> toJson() => {
        'aiMentor': aiMentor,
        'calendarAI': calendarAI,
        'staffManagement': staffManagement,
        'promotion': promotion,
        'canCreateInvoice': canCreateInvoice,
        'canViewInvoice': canViewInvoice,
      };
}

class UserModel {
  final String id;
  final String? businessId;
  final String? ownerId;
  final String name;
  final String salonName;
  final String phone;
  final String email;
  final String? avatarUrl;
  final String language;
  final String role;
  final String? createdAt;
  final DateTime? parsedCreatedAt;
  final Map<String, dynamic> permissions;
  final AdminControlsData adminControls;
  final Map<String, dynamic>? subscription;

  UserModel({
    required this.id,
    this.businessId,
    this.ownerId,
    required this.name,
    required this.salonName,
    required this.phone,
    required this.email,
    this.avatarUrl,
    required this.language,
    this.role = 'owner',
    this.createdAt,
    this.parsedCreatedAt,
    this.permissions = const {},
    this.adminControls = const AdminControlsData(),
    this.subscription,
  });

  /// Returns ownerId if present (for staff/manager), otherwise businessId, otherwise user id (for owner).
  String get effectiveBusinessId {
    if (ownerId != null && ownerId!.isNotEmpty) {
      return ownerId!;
    }
    if (businessId != null && businessId!.isNotEmpty) {
      return businessId!;
    }
    return id;
  }

  bool get isOwner => role.toLowerCase().trim() == 'owner';
  bool get isManager => role.toLowerCase().trim() == 'manager';
  bool get isStaff => role.toLowerCase().trim() == 'staff';
  bool get isAdmin => role.toLowerCase().trim() == 'admin';
  bool get isSalesperson {
    final r = role.toLowerCase().trim();
    return r == 'salesperson' || r == 'sales_person' || r == 'sales';
  }

  bool get isCompanyAgent {
    final r = role.toLowerCase().trim();
    return r == 'company_agent' ||
        r == 'agent' ||
        r == 'companyagent';
  }

  bool get isSupportTeam {
    final r = role.toLowerCase().trim();
    return r == 'support_team' ||
        r == 'support' ||
        r == 'support_staff' ||
        r == 'support_agent' ||
        r == 'supportteam';
  }

  /// Returns true if role is owner or if permissions[key] == true
  bool hasPermission(String key) {
    final userRole = role.toLowerCase().trim();
    if (userRole == 'owner' || userRole == 'admin') {
      return true;
    }
    return permissions[key] == true;
  }

  /// Returns true if adminControl is not explicitly false
  bool isAdminControlEnabled(String key) {
    return adminControls.hasAdminControl(key);
  }

  /// Checks both role permission & admin control layer
  bool canAccess(
    String permission, {
    String? adminControl,
  }) {
    if (!hasPermission(permission)) {
      return false;
    }

    if (adminControl != null && !isAdminControlEnabled(adminControl)) {
      return false;
    }

    return true;
  }

  /// Direct admin control getter for backwards compatibility
  bool hasAdminControl(String key) => isAdminControlEnabled(key);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final perms = json['permissions'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['permissions'])
        : <String, dynamic>{};

    final adminCtrl = json['adminControls'] is Map<String, dynamic>
        ? AdminControlsData.fromJson(Map<String, dynamic>.from(json['adminControls']))
        : const AdminControlsData();

    final sub = json['subscription'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['subscription'])
        : null;

    DateTime? dt;
    final createdStr = (json['createdAt'] ?? json['created_at'] ?? json['created_date'])?.toString();
    if (createdStr != null && createdStr.isNotEmpty) {
      try {
        dt = DateTime.parse(createdStr);
      } catch (_) {}
    }

    final String? parsedBusinessId = (json['business'] is Map
            ? (json['business']['_id'] ?? json['business']['id'])?.toString()
            : json['business']?.toString()) ??
        json['businessId']?.toString();

    final String? parsedOwnerId = (json['owner'] is Map
            ? (json['owner']['_id'] ?? json['owner']['id'])?.toString()
            : json['owner']?.toString()) ??
        json['ownerId']?.toString();

    final String? parsedSalonName = json['salonName']?.toString() ??
        json['businessName']?.toString() ??
        json['salon_name']?.toString() ??
        json['business_name']?.toString() ??
        (json['business'] is Map
            ? (json['business']['name'] ?? json['business']['salonName'] ?? json['business']['businessName'])?.toString()
            : null) ??
        (json['salon'] is Map
            ? (json['salon']['name'] ?? json['salon']['salonName'] ?? json['salon']['businessName'])?.toString()
            : null);

    return UserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      businessId: (parsedBusinessId != null && parsedBusinessId.isNotEmpty) ? parsedBusinessId : null,
      ownerId: (parsedOwnerId != null && parsedOwnerId.isNotEmpty) ? parsedOwnerId : null,
      name: (json['name'] ?? '').toString(),
      salonName: (parsedSalonName ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      avatarUrl: json['profileImage']?.toString(),
      language: (json['language'] ?? 'english').toString(),
      role: (json['role'] ?? 'owner').toString().toLowerCase().trim(),
      createdAt: createdStr,
      parsedCreatedAt: dt,
      permissions: perms,
      adminControls: adminCtrl,
      subscription: sub,
    );
  }

  String get initial {
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }
}